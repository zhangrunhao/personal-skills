#!/usr/bin/env bash
# 统计一个分支相对基线新增的代码行数，按业务、测试、文档分类。
#
#   count.sh <分支或提交> [基线]
#
# 在目标仓库目录下运行。基线缺省取 origin/HEAD 指向的分支。
# 对比范围是「基线...分支」，即从两者的分叉点算到分支末端。
# 只数新增行，含空行和注释；删除行单独列出，不进合计。
#
# 可用环境变量改归类，值为匹配仓库相对路径的扩展正则。
# 它们先于默认规则生效；一个文件命中多个变量时按下列顺序取第一个：
#   EXCLUDE_RE  排除的路径
#   DOC_RE      算作文档的路径
#   TEST_RE     算作测试的路径
#   BIZ_RE      算作业务的路径（用来改掉默认的排除、文档或测试归类）
# 注意：macOS 自带 bash 3.2 会把紧跟 $var 的多字节字符并入变量名，含中文的字符串里一律写 ${var}。

set -euo pipefail

die() {
  printf '%s\n' "$*" >&2
  exit 1
}

usage="用法: count.sh <分支或提交> [基线]"
[ $# -ge 1 ] && [ $# -le 2 ] || die "${usage}"

git rev-parse --git-dir >/dev/null 2>&1 || die "当前目录不是 Git 仓库"

head_ref="$1"
base_ref="${2:-}"

if [ -z "${base_ref}" ]; then
  base_ref="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || true)"
  if [ -z "${base_ref}" ]; then
    for candidate in origin/master origin/main master main; do
      if git rev-parse --verify --quiet "${candidate}^{commit}" >/dev/null; then
        base_ref="${candidate}"
        break
      fi
    done
  fi
  [ -n "${base_ref}" ] || die "找不到默认基线，请显式传入: ${usage}"
fi

git rev-parse --verify --quiet "${head_ref}^{commit}" >/dev/null || die "找不到分支或提交: ${head_ref}"
git rev-parse --verify --quiet "${base_ref}^{commit}" >/dev/null || die "找不到基线: ${base_ref}"

fork="$(git merge-base "${base_ref}" "${head_ref}")" || die "${base_ref} 与 ${head_ref} 没有共同祖先"
head_sha="$(git rev-parse --short "${head_ref}^{commit}")"
fork_sha="$(git rev-parse --short "${fork}")"

if [ "$(git rev-parse "${fork}")" = "$(git rev-parse "${head_ref}^{commit}")" ]; then
  die "${head_ref} 已经包含在 ${base_ref} 里，分叉点之后没有改动。
已合入的需求请改用合并提交统计:
  合并提交合入:  count.sh <合并提交>^2 <合并提交>^1
  squash 合入:   count.sh <该提交> <该提交>^"
fi

commits="$(git rev-list --count --no-merges "${fork}..${head_ref}")"

printf '范围: %s..%s (%s...%s)\n' "${fork_sha}" "${head_sha}" "${base_ref}" "${head_ref}"
printf '提交: %s 个，不含合并提交\n\n' "${commits}"

export EXCLUDE_RE="${EXCLUDE_RE:-}" TEST_RE="${TEST_RE:-}" DOC_RE="${DOC_RE:-}" BIZ_RE="${BIZ_RE:-}"

git -c core.quotePath=false diff --numstat -M "${fork}" "${head_ref}" | awk -F '\t' '
function fmt(n,   s, out) {
  s = sprintf("%d", n); out = ""
  while (length(s) > 3) {
    out = "," substr(s, length(s) - 2) out
    s = substr(s, 1, length(s) - 3)
  }
  return s out
}
# 重命名在 numstat 里写成 a/{old => new}/c 或 old => new，取新路径。
function newpath(p,   i, j, k) {
  i = index(p, "{"); j = index(p, " => "); k = index(p, "}")
  if (i && j > i && k > j) {
    p = substr(p, 1, i - 1) substr(p, j + 4, k - j - 4) substr(p, k + 1)
    gsub(/\/\//, "/", p)
    return p
  }
  if (j) return substr(p, j + 4)
  return p
}
function classify(p) {
  # 环境变量给的规则在前，否则改不掉默认归类。
  if (exclude_extra != "" && p ~ exclude_extra) return "排除"
  if (doc_extra != "" && p ~ doc_extra) return "文档"
  if (test_extra != "" && p ~ test_extra) return "测试"
  if (biz_extra != "" && p ~ biz_extra) return "业务"
  if (p ~ exclude_default) return "排除"
  if (p ~ doc_default) return "文档"
  if (p ~ test_default) return "测试"
  return "业务"
}
BEGIN {
  exclude_extra = ENVIRON["EXCLUDE_RE"]; test_extra = ENVIRON["TEST_RE"]; doc_extra = ENVIRON["DOC_RE"]
  biz_extra = ENVIRON["BIZ_RE"]

  # 锁文件、构建产物、快照和图片资源不算手写代码。
  exclude_default = "(^|/)(package-lock\\.json|npm-shrinkwrap\\.json|pnpm-lock\\.yaml|yarn\\.lock|bun\\.lockb?|Cargo\\.lock|go\\.sum|poetry\\.lock|uv\\.lock|Gemfile\\.lock|composer\\.lock)$" \
    "|(^|/)(node_modules|dist|coverage|__snapshots__)/" \
    "|\\.(snap|map|svg)$|\\.min\\.(js|css)$"

  doc_default = "\\.(md|mdx|markdown|rst|adoc)$"

  test_default = "(^|/)(__tests__|__mocks__|__fixtures__|tests?|e2e|cypress|fixtures)/" \
    "|\\.(test|spec|e2e)\\.[^/]+$" \
    "|_test\\.(go|py|rb)$|(^|/)test_[^/]+\\.py$|Tests?\\.(java|kt|cs)$" \
    "|(^|/)(vitest|jest|playwright|cypress)\\.(config|setup)\\.[^/]+$"

  order[1] = "业务"; order[2] = "测试"; order[3] = "文档"; order[4] = "排除"
}
{
  path = newpath($3)
  if ($1 == "-") { cls = "排除"; add = 0; del = 0; note = "  [二进制]" }
  else { cls = classify(path); add = $1; del = $2; note = "" }
  n[cls]++
  added[cls] += add; deleted[cls] += del
  line[cls, n[cls]] = sprintf("%s  %6d  %6d  %s%s", cls, add, del, path, note)
}
END {
  if (NR == 0) { print "范围内没有文件改动"; exit 1 }
  print "类别    新增    删除  文件"
  for (i = 1; i <= 4; i++) {
    c = order[i]
    for (k = 1; k <= n[c]; k++) print line[c, k]
  }
  printf "\n删除行（未计入）: 业务 %s，测试 %s，文档 %s\n\n", fmt(deleted["业务"]), fmt(deleted["测试"]), fmt(deleted["文档"])
  printf "业务: %s\n", fmt(added["业务"])
  printf "测试: %s\n", fmt(added["测试"])
  printf "文档: %s\n", fmt(added["文档"])
  printf "合计: %s\n", fmt(added["业务"] + added["测试"] + added["文档"])
}
'
