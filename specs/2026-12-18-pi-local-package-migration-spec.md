# Pi 本地 Skill 包与旧入口迁移规格

**状态：待执行。** 本文是下一会话的交接规格，不是迁移完成记录。目标是让用户决定何时启动任务，由已启动的 Skill 决定本次任务需要读取哪些内部能力。

## 1. 接手时先确认版本

2026-12-18 编写本规格时，仓库为 `zhangrh-agent-skills`，分支 `main`，规格提交前的基线为 `34d6f16`。本机 Pi 为 1.10.0。以下是当时的快照，执行前重新核对。

| 范围 | 当时状态 |
| --- | --- |
| 已提交的基线 | 仍是逐项软链接安装，花叔设计入口在 `skills/`。本次提交仅包含规格。 |
| 原工作区 | 已有未提交的 Pi 本地包、安装脚本、自写 Skill、Wrapper、README 和维护规则改动，也有较早的 lint 修复。`package.json` 和 `wrappers/` 尚未被 Git 跟踪。 |
| 隔离验证 | 此前在临时用户目录试过新装、重复安装、旧链接迁移及卸载。Pi 加载器识别到 12 个手动入口，自动匹配列表中本包为 0 项。未验证正式环境的实际对话。 |
| 正式环境 | 尚未注册本地包。存在 13 个旧链接、一个独立的 Pi Superpowers 入口、旧的全局调度规则和路径过滤配置。 |

**不要把规格提交当作实现提交。** 优先在原工作区执行，先读 `AGENTS.md`、`README.md`、`scripts/link.sh`、`vendors.list`，再检查 `git status --short --untracked-files=all`、`git diff`、`git diff --cached` 及未跟踪文件。不要执行 `reset`、`clean` 或覆盖现有改动。若从干净克隆接手，先取回原工作区改动或按下文补齐实现并验证，不能直接用旧脚本操作本机。

## 2. 目标与边界

- 只维护 Pi。一个本地包，9 个自写 Skill、3 个第三方 Wrapper。其他 Pi 扩展提供的命令不在此计数内。不修改其他客户端配置，不卸载其他工具。
- **入口全部手动，内部按需组合。** 普通对话不自动选择本包；明确输入 `/skill:名称` 后，在该任务范围内可继续读取依赖，不需要用户逐步重新输入命令。
- `disable-model-invocation: true` 控制 Pi 的自动选择，不是文件访问权限。全局或项目指令不能以“自动读取内部文件”的方式绕过该入口。任务结束、取消或换题后不延续流程。
- 启动 Skill 不等于授权写回、委派、提交、推送、部署或使用付费服务。保留原有确认条件和项目边界。本规格本身不授权改写真实用户配置；取得本机迁移授权后才执行第 5 节。

## 3. 资源与调用契约

仓库根目录的 `package.json` 声明 `name: zhangrh-agent-skills`、`private: true`，`pi.skills` 只包含 `./skills`、`./wrappers`。不把 `_vendors` 作为 Pi 资源目录，不建立逐项软链接。入口目录名与 `SKILL.md` 的 `name` 一致，包含非空 `description` 和布尔字段 `disable-model-invocation: true`，两个目录之间不能重名。

### 自写入口

| 场景 | 命令名 |
| --- | --- |
| 写作与周报 | `zhangrh-write-blog`、`zhangrh-write-t5t-log` |
| 简历 | `zhangrh-structure-resume`、`zhangrh-write-resume-project` |
| 工程 | `zhangrh-manage-project-docs`、`zhangrh-count-code` |
| 英语学习 | `zhangrh-correct-english-diary`、`zhangrh-prepare-video-transcript` |
| 个人复盘 | `zhangrh-record-steering-event` |

自写 Skill 可以是独立入口，也可以被其他入口复用。内部调用指按明确条件读取指令，不是模拟用户发命令。路径相对于调用方的 `SKILL.md` 解析。只重排简历时不加载项目写作指令；确需核实或改写项目时，结构 Skill 读取 `../zhangrh-write-resume-project/SKILL.md`，沿用目标岗位与篇幅，完成后返回。单独写项目不反向启动整份简历流程。

### 第三方入口

`vendors.list` 只管理 `来源名|仓库|锁定版本`。上游原件位于 `${VENDORS_DIR:-$HOME/Documents/project/_vendors}`，包装入口位于 `wrappers/<命令名>/SKILL.md`。来源名与命令名可以不同。包装只负责定位、触发边界和流程衔接，不复制上游正文、脚本或素材。自定义 `VENDORS_DIR` 时，安装和启动 Pi 使用同一绝对路径。

| 唯一对外入口 | 上游相对路径 | 预期行为 |
| --- | --- | --- |
| `grill-me` | `mattpocock/skills/productivity/grilling/SKILL.md` | 直接读取访谈规则，分轮追问，不注册 `grilling`。访谈结束不自动实施，未获授权不派子代理。 |
| `huashu-design` | `huashu-design/SKILL.md` | 手动启动，资源从上游目录解析。外部生成、付费或发送非公开素材前先确认。 |
| `superpowers` | `superpowers/skills/<模块名>/SKILL.md` | 只注册一个入口。允许指定单项或完整流程，不预加载整包，不启动全局自动调度。 |

Superpowers 单项请求到指定步骤即停。完整流程按已确认的进度衔接：需求与设计 → `writing-plans` → 获准后 `executing-plans` → 审查与验证 → 仅在有独立开发分支时考虑 `finishing-a-development-branch`。上游指令缺失时说明缺口，停止依赖该模块的操作，不自行安装或退回全量注册。

## 4. 安装与维护

保留 `scripts/link.sh` 作为兼容命令名，不再把上游仓库或单个目录直接链接给客户端。

| 操作 | 契约 |
| --- | --- |
| `./scripts/link.sh list` | 展示 Pi 包及可识别的旧链接，不改配置。 |
| `./scripts/link.sh apply` | 用于新装或同步锁定版本。检查命名、手动标志和入口冲突；同步上游后用 `pi install` 注册仓库绝对路径。重复执行不重复注册。遇到旧链接提示迁移，不删除。 |
| `./scripts/link.sh migrate` | 用于旧版。先完整检查冲突，成功注册后才撤下本仓库管理的旧链接。不可用 `apply` 代替。 |
| 日常编辑 | 直接改原件，在 Pi 会话执行 `/reload`，不重复安装。 |
| 卸载 | 在仓库根目录运行 `pi remove "$PWD"` 后 `/reload`。保留仓库、上游及无关配置。 |

上游版本以清单为准。来源不匹配、工作区有改动、版本不可达或所需文件缺失时，不强制覆盖或继续切换。检查 README 的安装说明、12 个命令示例、内部模块说明、改名及更新记录；同步仓库 `AGENTS.md`。保留项目原有的手动触发和变更记录约定，不新增独立安装手册。

## 5. 本机迁移（下一会话执行）

### 预检与备份

1. 确认实际仓库路径、`pi --version`、`pi list` 和 `./scripts/link.sh list`。解析 `PI_CODING_AGENT_DIR`（默认 `~/.pi/agent`）、旧版 `SKILLS_DIR`（默认 `~/.agents/skills`）及 `VENDORS_DIR`。检查实际加载路径、同名命令、软链接目标、上游版本和未提交改动。不要输出令牌或整份个人设置。
2. 在临时 `HOME` 和 `PI_CODING_AGENT_DIR` 中先通过第 6 节的隔离验收。临时上游目录和旧链接目录也必须隔离，避免测试误改正式入口。
3. 将原 Pi 用户目录中的 `AGENTS.md`、`settings.json`、独立的 `skills/superpowers/`、受管旧链接的路径与原始 `readlink` 目标备份到所有技能扫描目录之外。记录原包清单和上游版本，保留原权限，核对可恢复性。备份不进公开仓库。发现非预期内容时先停止核对。

### 切换

1. 比较旧 Pi Superpowers 入口与新 Wrapper 的单项、阶段衔接及授权规则。保留需要的定制后，将旧入口移出扫描范围。它是实际目录，不是软链接；仅在原父目录改名仍可能被发现。
2. 只调整 Pi 用户 `AGENTS.md` 中冲突的触发规则：去掉普通对话按任务自动读 Superpowers 模块、主动建议启动完整流程和旧绝对路径。保留轻量默认、权限限制、本地文件链接等无关约定。检查 `settings.json`，只移除确认已废弃的旧过滤项 `!~/.agents/skills/superpowers/**`，保留其他过滤项、插件和包。
3. 确认新入口和上游文件齐备后，在仓库根目录执行 `./scripts/link.sh migrate`。由 `pi install` 管理本地包注册，不手工覆盖整个 `packages` 数组。注册失败不撤链接。清理前逐个复核链接类型和目标，仅撤下与本仓库旧路径精确匹配的链接。
4. 本机快照的 13 个旧链接为 9 个自写入口、`huashu-design`、`grill-me`、`grilling` 和整包 `superpowers`。数量仅供复核，不能按名称批量删除。真实目录、普通文件、其他来源的同名链接一律不覆盖、不删除。
5. 在用户当前 Pi 会话执行 `/reload` 或重启后验收。执行者无法操作当前会话时，明确提示用户执行并把交互验证列为待确认，不能用另一进程的结果冒充当前会话已刷新。

## 6. 验收与回退

| 检查 | 通过条件 |
| --- | --- |
| 隔离安装 | 新装、重复安装、升级、迁移、卸载分别验证。本地包只注册一次；卸载后不再由本包提供命令。无关包与链接保留。 |
| 异常路径 | 同名真实目录、未知链接、上游有改动、安装失败时停止；注册前失败不撤旧链接。迁移中断后可根据备份恢复，不依赖猜测。 |
| Pi 发现 | `pi list` 确认注册路径。用 Pi 资源加载器核对本包来源：12 个不重名的手动入口、自动匹配 0 项、无重复诊断。检查实际命令列表，不能只数文件或只看 `pi list`。 |
| 调用范围 | 普通对话不自动读本包；整份简历排序不触发项目改写，指定项目改写可单向复用并返回；`grill-me` 可读访谈指令；Superpowers 单项不扩展为完整流程。不得为验收触发付费、发布或高风险操作。 |
| 质量与交接 | 检查 Markdown 链接、入口元数据、Shell 语法、ShellCheck、pi-lens 和 `git diff --check`。报告真实检查结果、备份位置、保留项、未验收项及剩余 Git 改动。 |

若正式切换不完整，停止继续清理。只移除本次新注册的包，按备份恢复原入口、配置中本次修改的字段及已撤下的旧链接。若有并发修改，先比对，不整文件盲目覆盖。重新加载并核对恢复后的入口。不得用 `git reset --hard`、清空技能目录或修改第三方源码来回退。

## 下一会话启动语

> 请先读本规格及仓库 AGENTS.md，核对本地未提交实现和实际 Pi 配置。按规格补齐缺口并完成隔离验收。获准进行本机切换后，先备份再迁移，报告实际入口、验证结果和回退位置。不要修改其他客户端，不要顺带提交或推送。
