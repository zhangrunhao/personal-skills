#!/usr/bin/env bash
# 校验项目文档结构是否符合《项目文档治理规范》的机械条款。
# 只报可机械判定的问题；语义判断（事实/决定是否混写、可信度顺序）需人工核对 SKILL.md。
#
#   bash scripts/check-docs.sh [项目根目录]   默认当前目录
#
# 只检查 <项目根目录>/docs，暂不处理多项目仓库里的子工程。
#
# 输出：每行 "ERROR|WARN  <相对路径>  <问题>"；有 ERROR 时退出码 1。
# 注意：macOS 自带 bash 3.2 会把紧跟 $var 的多字节字符并入变量名，含中文的字符串一律写 ${var}。

set -uo pipefail

ROOT="${1:-.}"
DOCS="${ROOT}/docs"
errors=0
warns=0

say() {
  local level="$1" path="$2" msg="$3"
  printf '%s  %-44s %s\n' "${level}" "${path}" "${msg}"
  if [ "${level}" = "ERROR" ]; then
    errors=$((errors + 1))
  else
    warns=$((warns + 1))
  fi
}

rel() {
  printf '%s' "${1#"${ROOT}"/}"
}

# 1. 目录骨架
if [ ! -d "${DOCS}" ]; then
  say ERROR "docs/" "缺少 docs/ 目录"
  printf '\n错误 %s 项，警告 %s 项\n' "${errors}" "${warns}"
  exit 1
fi
for sub in current changes archive; do
  [ -d "${DOCS}/${sub}" ] || say ERROR "docs/${sub}/" "缺少该目录"
done
[ -f "${DOCS}/README.md" ] || say ERROR "docs/README.md" "缺少文档入口"
[ -f "${ROOT}/AGENTS.md" ] || say WARN "AGENTS.md" "缺少 Agent 工作入口"
if [ -f "${ROOT}/AGENTS.md" ] && ! grep -q "docs/current" "${ROOT}/AGENTS.md"; then
  say WARN "AGENTS.md" "未提及 docs/current 的文档规则"
fi

# 2. current：无日期前缀、单份不超过 300 行
if [ -d "${DOCS}/current" ]; then
  while IFS= read -r file; do
    base="$(basename "${file}")"
    case "${base}" in
      [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]*) say WARN "$(rel "${file}")" "current 文件名不应带日期前缀" ;;
    esac
    lines="$(wc -l < "${file}" | tr -d ' ')"
    if [ "${lines}" -gt 300 ]; then
      say ERROR "$(rel "${file}")" "current 文档 ${lines} 行，超过 300 行上限，应按文档边界拆分"
    fi
  done < <(find "${DOCS}/current" -type f -name "*.md")
fi

# 3. changes：扁平目录、命名格式
if [ -d "${DOCS}/changes" ]; then
  while IFS= read -r dir; do
    say ERROR "$(rel "${dir}")" "changes 必须是扁平目录，不应有子目录"
  done < <(find "${DOCS}/changes" -mindepth 1 -type d)
  while IFS= read -r file; do
    base="$(basename "${file}")"
    if ! printf '%s' "${base}" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9]+(-[a-z0-9]+)*(-spec|-plan)?\.md$'; then
      say ERROR "$(rel "${file}")" "命名应为 YYYY-MM-DD-topic[-spec|-plan].md（kebab-case）"
    fi
  done < <(find "${DOCS}/changes" -maxdepth 1 -type f -name "*.md")
fi

# 4. archive：只一层 YYYY-MM，文件日期与月份目录一致
#    直接放在 archive/ 根下的文件不检查，也不报错。
if [ -d "${DOCS}/archive" ]; then
  while IFS= read -r dir; do
    base="$(basename "${dir}")"
    if ! printf '%s' "${base}" | grep -Eq '^[0-9]{4}-[0-9]{2}$'; then
      say ERROR "$(rel "${dir}")" "archive 目录名应为 YYYY-MM"
      continue
    fi
    while IFS= read -r deeper; do
      say ERROR "$(rel "${deeper}")" "archive 不应再分更深层目录"
    done < <(find "${dir}" -mindepth 1 -type d)
    while IFS= read -r file; do
      base_file="$(basename "${file}")"
      prefix="$(printf '%s' "${base_file}" | cut -c1-7)"
      if ! printf '%s' "${base_file}" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}-.+\.md$'; then
        say ERROR "$(rel "${file}")" "archive 文件名应以 YYYY-MM-DD- 开头"
      elif [ "${prefix}" != "${base}" ]; then
        say ERROR "$(rel "${file}")" "文件月份 ${prefix} 与所在目录 ${base} 不一致"
      fi
    done < <(find "${dir}" -maxdepth 1 -type f -name "*.md")
  done < <(find "${DOCS}/archive" -mindepth 1 -maxdepth 1 -type d)
fi

# 5. 疑似凭据
while IFS= read -r file; do
  hits="$(grep -nE '(AKIA[0-9A-Z]{12,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|(password|passwd|secret|token|access[_-]?key)[[:space:]]*[:=][[:space:]]*[^[:space:]]{6,})' "${file}" 2>/dev/null | head -3)"
  if [ -n "${hits}" ]; then
    say WARN "$(rel "${file}")" "疑似凭据，请人工确认"
  fi
done < <(find "${DOCS}" -type f -name "*.md")

# 6. changes 中 spec/plan 配对提示
if [ -d "${DOCS}/changes" ]; then
  while IFS= read -r spec; do
    plan="${spec%-spec.md}-plan.md"
    [ -f "${plan}" ] || say WARN "$(rel "${spec}")" "有 spec 没有同日同 topic 的 plan（如确无 plan 可忽略）"
  done < <(find "${DOCS}/changes" -maxdepth 1 -type f -name "*-spec.md")
fi

printf '\n错误 %s 项，警告 %s 项\n' "${errors}" "${warns}"
[ "${errors}" -eq 0 ] || exit 1
