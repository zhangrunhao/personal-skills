#!/usr/bin/env bash
# 保留原命令名。Pi 直接注册本地包，不再创建逐个 Skill 的软链接。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
VENDORS_DIR="${VENDORS_DIR:-${HOME}/Documents/project/_vendors}"
PI_DIR="${PI_CODING_AGENT_DIR:-${HOME}/.pi/agent}"
LEGACY_DIR="${SKILLS_DIR:-${HOME}/.agents/skills}"

fail() { printf '%s\n' "$*" >&2; exit 1; }

# 旧版软链接只在显式迁移时撤下，且必须和旧脚本写入的目标完全一致。
legacy_entry() {
  local action="$1" name="$2" path="${LEGACY_DIR}/$2" target
  shift 2
  if [ ! -e "${path}" ] && [ ! -L "${path}" ]; then return; fi
  for target in "$@"; do
    # 保留原始目标末尾可能存在的换行，避免命令替换将不同目标视为相同。
    if [ -L "${path}" ] && [ "$(readlink -n "${path}" && printf .)" = "${target}." ]; then
      case "${action}" in
        apply) fail "发现旧入口 ${path}。请先阅读 README 的迁移说明，再运行 ./scripts/link.sh migrate。" ;;
        check) printf '旧入口 %s -> %s\n' "${path}" "${target}" ;;
        unlink) unlink "${path}" ;;
      esac
      return
    fi
  done
  fail "${name} 存在非本仓库管理的入口，请手动核对：${path}"
}

legacy_links() {
  local action="$1" dir
  for dir in "${REPO_ROOT}"/skills/*; do
    [ -f "${dir}/SKILL.md" ] || continue
    legacy_entry "${action}" "${dir##*/}" "${dir}"
  done
  legacy_entry "${action}" huashu-design "${REPO_ROOT}/wrappers/huashu-design" "${REPO_ROOT}/skills/huashu-design"
  legacy_entry "${action}" grill-me "${VENDORS_DIR}/mattpocock/skills/productivity/grill-me"
  legacy_entry "${action}" grilling "${VENDORS_DIR}/mattpocock/skills/productivity/grilling"
  legacy_entry "${action}" superpowers "${VENDORS_DIR}/superpowers/skills"
}

check_pi() {
  node "${REPO_ROOT}/scripts/check-pi.mjs" "${PI_DIR}" "${LEGACY_DIR}" "$1"
}

# 验证 Wrapper 真正依赖的文件，而不是按命令名猜测上游目录。
check_vendor_files() {
  local dest="$1" commit="$2" file
  local -a files
  case "${dest##*/}" in
    huashu-design) files=(SKILL.md) ;;
    mattpocock) files=(skills/productivity/grilling/SKILL.md) ;;
    superpowers)
      files=(
        skills/{brainstorming,writing-plans,executing-plans,using-git-worktrees}/SKILL.md
        skills/{test-driven-development,systematic-debugging,verification-before-completion}/SKILL.md
        skills/{dispatching-parallel-agents,subagent-driven-development,finishing-a-development-branch}/SKILL.md
        skills/{requesting-code-review,receiving-code-review,diagnosing-superpowers,using-superpowers,writing-skills}/SKILL.md
      ) ;;
    *) fail "未配置上游入口检查：${dest}" ;;
  esac
  for file in "${files[@]}"; do
    if [ "${commit}" = worktree ]; then
      [ -f "${dest}/${file}" ] && [ -s "${dest}/${file}" ] || fail "缺少上游文件：${dest}/${file}"
    else
      git -C "${dest}" cat-file -e "${commit}:${file}" || fail "锁定版本缺少上游文件：${dest}/${file}"
    fi
  done
}

sync_vendors() {
  local name repo ver dest commit changes i seen='|'
  local -a dirs commits
  mkdir -p "${VENDORS_DIR}"
  # 先核对所有来源、工作区和目标版本，避免检查到后面的冲突时前几个已被切换。
  while IFS='|' read -r name repo ver || [ -n "${name}" ]; do
    case "${name}" in ''|'#'*) continue ;; esac
    [[ "${name}" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "无效的第三方目录名：${name}"
    [[ -n "${repo}" && -n "${ver}" && "${ver}" != *'|'* ]] || fail "请检查 vendors.list 中的 ${name} 来源和版本"
    [[ "${seen}" != *"|${name}|"* ]] || fail "重复的上游来源：${name}"
    seen="${seen}${name}|"
    dest="${VENDORS_DIR}/${name}"
    [ ! -L "${dest}" ] || fail "上游目录不能是软链接：${dest}"
    if [ ! -e "${dest}" ]; then
      git clone --quiet -- "${repo}" "${dest}"
    fi
    [ -d "${dest}/.git" ] && [ "$(git -C "${dest}" remote get-url origin)" = "${repo}" ] || fail "上游地址不匹配：${dest}"
    changes="$(git -C "${dest}" status --porcelain --untracked-files=all)"
    [ -z "${changes}" ] || fail "上游有未提交的改动：${dest}"
    if ! commit="$(git -C "${dest}" rev-parse --verify --quiet --end-of-options "${ver}^{commit}")"; then
      git -C "${dest}" fetch --tags --quiet origin
      commit="$(git -C "${dest}" rev-parse --verify --quiet --end-of-options "${ver}^{commit}")" || fail "找不到上游版本：${name} @ ${ver}"
    fi
    check_vendor_files "${dest}" "${commit}"
    dirs+=("${dest}")
    commits+=("${commit}")
  done < "${REPO_ROOT}/vendors.list"
  for name in superpowers mattpocock huashu-design; do
    [[ "${seen}" = *"|${name}|"* ]] || fail "vendors.list 缺少来源：${name}"
  done
  for i in "${!dirs[@]}"; do
    dest="${dirs[i]}"
    commit="${commits[i]}"
    if [ "$(git -C "${dest}" rev-parse HEAD)" != "${commit}" ]; then
      git -C "${dest}" checkout --quiet --no-overwrite-ignore --detach "${commit}"
    fi
    check_vendor_files "${dest}" worktree
    printf '上游 %s @ %s\n' "${dest##*/}" "${commit}"
  done
}

case "${1:-apply}" in
  apply|migrate)
    command -v pi >/dev/null || fail '请先安装 Pi 并将 pi 加入 PATH。'
    command -v node >/dev/null || fail '请将 Node.js 加入 PATH 以核对 Pi 入口。'
    [[ "${VENDORS_DIR}" = /* ]] || fail 'VENDORS_DIR 必须是绝对路径。'
    if [ "${1:-apply}" = migrate ]; then legacy_links check; else legacy_links apply; fi
    check_pi preflight
    sync_vendors
    pi install "${REPO_ROOT}"
    check_pi registered
    if [ "${1:-apply}" = migrate ]; then
      legacy_links verify
      legacy_links unlink
    fi
    printf '已注册本地包 %s。请在 Pi 中执行 /reload。\n' "${REPO_ROOT}"
    ;;
  list) pi list; legacy_links check ;;
  *) fail "用法: ./scripts/link.sh {apply|migrate|list}；卸载请执行 pi remove \"${REPO_ROOT}\"。" ;;
esac
