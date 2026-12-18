#!/usr/bin/env bash
# 按本仓库内容建立 skill 入口，只建符号链接，不复制文件。
#
#   scripts/link.sh apply          链接自写 skill，并按 vendors.list 克隆、锁定版本、链接第三方 skill
#   scripts/link.sh list           查看当前入口和失效链接
#   scripts/link.sh remove <名称>   撤下 list 显示的某个入口
#
# 可用环境变量覆盖落点：VENDORS_DIR、SKILLS_DIR。
# 注意：macOS 自带 bash 3.2 会把紧跟 $var 的多字节字符并入变量名，含中文的字符串里一律写 ${var}。

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="${REPO_ROOT}/vendors.list"
VENDORS_DIR="${VENDORS_DIR:-${HOME}/Documents/project/_vendors}"
SKILLS_DIR="${SKILLS_DIR:-${HOME}/.agents/skills}"

log() { printf '%s\n' "$*"; }

read_manifest() {
  [ -f "${MANIFEST}" ] || return 0
  while IFS='|' read -r name repo ver _rest; do
    case "${name}" in ''|'#'*) continue ;; esac
    if [ -z "${ver}" ]; then
      log "跳过清单中缺版本的条目: ${name}"
      continue
    fi
    printf '%s|%s|%s\n' "${name}" "${repo}" "${ver}"
  done < "${MANIFEST}"
}

link_own() {
  local dir name target
  for dir in "${REPO_ROOT}"/skills/*/; do
    [ -f "${dir}/SKILL.md" ] || continue
    name="$(basename "${dir}")"
    target="${dir%/}"
    ln -sfn "${target}" "${SKILLS_DIR}/${name}"
    log "链接 ${name} -> ${target}"
  done
}

link_vendors() {
  local name repo ver dest skill target
  while IFS='|' read -r name repo ver; do
    dest="${VENDORS_DIR}/${name}"
    if [ -d "${dest}/.git" ]; then
      git -C "${dest}" fetch --tags --quiet origin
    else
      log "克隆 ${repo} -> ${dest}"
      git clone --quiet "${repo}" "${dest}"
    fi
    git -C "${dest}" checkout --quiet "${ver}"
    # 官方 grill-me 依赖 grilling，只暴露这两个入口，不扫描整套技能。
    if [ "${name}" = mattpocock ]; then
      for skill in grill-me grilling; do
        target="${dest}/skills/productivity/${skill}"
        if [ ! -f "${target}/SKILL.md" ]; then
          log "缺少官方 skill: ${target}/SKILL.md" >&2
          return 1
        fi
        if [ -e "${SKILLS_DIR}/${skill}" ] && [ ! -L "${SKILLS_DIR}/${skill}" ]; then
          log "拒绝覆盖非链接入口: ${SKILLS_DIR}/${skill}" >&2
          return 1
        fi
        ln -sfn "${target}" "${SKILLS_DIR}/${skill}"
        log "链接 ${skill} -> ${target} 版本 ${ver}"
      done
    elif [ -f "${REPO_ROOT}/skills/${name}/SKILL.md" ]; then
      # link_own 已建立同名入口，保留本地触发规则，不直接暴露上游技能。
      if [ ! -f "${dest}/SKILL.md" ]; then
        log "缺少上游 skill: ${dest}/SKILL.md" >&2
        return 1
      fi
      log "保留本地入口 ${name}，上游 ${dest} 版本 ${ver}"
    elif [ -d "${dest}/skills" ]; then
      ln -sfn "${dest}/skills" "${SKILLS_DIR}/${name}"
      log "链接整包 ${name} -> ${dest}/skills 版本 ${ver}"
    else
      log "警告: ${name} 没有 skills/ 目录，未链接"
    fi
  done < <(read_manifest)
}

cmd_apply() {
  mkdir -p "${SKILLS_DIR}" "${VENDORS_DIR}"
  link_own
  link_vendors
  log "完成，入口目录: ${SKILLS_DIR}"
}

cmd_list() {
  if [ ! -d "${SKILLS_DIR}" ]; then
    log "${SKILLS_DIR} 不存在"
    return 0
  fi
  local path target
  for path in "${SKILLS_DIR}"/*; do
    [ -e "${path}" ] || [ -L "${path}" ] || continue
    target="$(readlink "${path}" 2>/dev/null || printf '%s' '-')"
    if [ -d "${path}" ]; then
      log "$(basename "${path}") -> ${target}"
    else
      log "$(basename "${path}") -> ${target}  [失效]"
    fi
  done
}

cmd_remove() {
  local name="${1:-}"
  if [ -z "${name}" ]; then
    log "用法: scripts/link.sh remove <名称>"
    exit 1
  fi
  rm -f "${SKILLS_DIR}/${name}"
  log "已撤下入口: ${name}（clone 与仓库原件保留）"
}

case "${1:-apply}" in
  apply) cmd_apply ;;
  list) cmd_list ;;
  remove)
    shift
    cmd_remove "${1:-}"
    ;;
  *)
    log "用法: scripts/link.sh {apply|list|remove <名称>}"
    exit 1
    ;;
esac
