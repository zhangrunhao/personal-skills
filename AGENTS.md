# AGENTS.md

本仓库是仅供 Pi 使用的本地 Skill 包。`package.json` 的 `pi.skills` 只注册 `skills/` 和 `wrappers/`，不再向客户端目录逐项建软链接。

## 文档治理

- 根目录 [README.md](README.md) 面向使用者，保留安装与迁移、Skill 索引、用法和更新记录。项目文档从 [docs/README.md](docs/README.md) 进入。Skill 原件和配套材料仍随各自入口维护。
- `docs/current/` 只写当前事实和已确认且仍有效的决定，两者分开写，开头先给结论。文件名用简短、稳定的主题词，不带日期。仅此目录的单篇文档限 300 行，超出时按主题拆分，不靠合并长段落规避。
- 实现以当前代码、测试、构建和当次验证为准；决定、契约和政策以 `docs/current/` 中的有效记录为准。两者冲突时保留决定，写明实现差距，按缺陷处理。外部状态注明验证日期，未核实的不写成现状。
- `docs/changes/` 平铺未结束的变更材料。若有 spec 或 plan，分别命名为 `YYYY-MM-DD-topic-spec.md`、`YYYY-MM-DD-topic-plan.md`。同一变更沿用首次形成的日期和同一个简短的 kebab-case 主题。
- 变更完成并验证后，先更新受影响的 `docs/current/`，再归档已有材料。变更取消时，先在材料中写明取消结论和原因，再按相同顺序更新和归档。讨论或调查结束后也要先提炼仍有效的结论，再归档过程。
- `docs/archive/YYYY-MM/` 按文件名的日期归档，只在需要时建月份目录，不再分层。保留 spec、plan 的原名，其他记录用 `YYYY-MM-DD-topic.md`。移动后同步修复索引和链接。
- 同一事实只在一个仓库维护权威来源，其他仓库用摘要和链接。公开文档不写私有基础设施信息，任何文档都不得保存凭据或 `.env` 实际值。
- 修改项目文档后，从仓库根目录运行 `bash skills/zhangrh-manage-project-docs/scripts/check-docs.sh .`，另行核对事实、决定和链接。

## 管理规则

- 自写 skill 放 `skills/<名称>/`，目录名与 `SKILL.md` 的 `name` 字段一致。新建自写 skill 用 `zhangrh-<动词原形>-<操作对象>`，采用小写 kebab-case，例如 `zhangrh-write-resume-project`。第三方 Wrapper 保留已约定的对外命令名。
- 第三方来源在 `vendors.list` 登记 `来源名|仓库|锁定版本`，上游仅检出到仓库外的 `_vendors/`。每个对外命令在 `wrappers/<命令名>/SKILL.md` 提供一个本地入口。目录名与 `name` 一致，不能与 `skills/` 重名。命令名可不同于来源名，例如 `grill-me` 使用 `mattpocock` 的 `grilling`。
- Wrapper 只写本地调用约束、上游定位和衔接方式。不要复制上游指令、脚本或素材，也不要将上游原件或内部模块注册给 Pi。
- 首次安装或升级 `vendors.list` 后运行 `./scripts/link.sh apply`。本地包已安装时，改 Skill 只需在 Pi 中 `/reload`。旧版迁移须先核对同名入口和全局规则，再按 README 显式执行 `migrate`。不要擅自改写全局配置。
- 更新第三方版本时同步核对 `vendors.list`、安装脚本检查的上游文件、README 的来源链接与更新记录，不改上游工作区。
- 调整安装方式时隔离 `HOME`、`PI_CODING_AGENT_DIR`、`VENDORS_DIR` 和 `SKILLS_DIR`，验证新装、重复安装、升级、迁移、卸载及失败保留原入口。用 Pi 资源加载器和实际命令列表检查来源，确认所有对外入口可发现、默认不进模型提示词，内部模块不重复注册。

## 写个人 skill

- 写或改 skill 是写作，不是软件开发。不调用 superpowers 的任何 skill，包括 `using-superpowers`、`brainstorming`、`writing-skills`、`writing-plans`、`test-driven-development` 和各类 review。
- 直接改 `SKILL.md`，同步维护根目录 `README.md` 中对应的介绍和更新记录。不写 spec 和 plan，不开分支，不派子代理做对照测试。
- 改动依据来自真实使用中的不满意，一次只改对应的那一处。
- **入口手动，内部按需。** 自写 Skill 和 Wrapper 都在 frontmatter 中单独一行写 `disable-model-invocation: true`。由用户通过 `/skill:名称` 启动任务，普通对话不自动匹配。
- 已启动的 Skill 可以在同一任务中按明确条件读取所需的其他 Skill，无需用户重复发命令。写清相对路径、何时读取、何时返回，避免循环或扩大授权。例如整理整份简历时可调用项目写作能力，只调顺序时不加载。

## 每个 Skill 的介绍与更新记录

- **首次收录只写介绍。** 每个可用 Skill 在根目录 `README.md` 中有独立小节，说明适用场景、需要的材料、输出和一个调用示例。自写 Skill 同步加入页首索引并链接到原件；第三方注明来源和入口。现有介绍作为首版，不补写历史，不建空日志。
- **此后每次更新都要记。** 修改 Skill 指令、参考材料、配套脚本、名称、入口或引入的第三方版本时，在同一次改动中核对并按需修订介绍和示例，在对应小节末尾的「更新记录」中新增一条。首次更新时才创建记录区，最新一条放最前，保留旧记录。
- 涉及多个 Skill 时分别记录各自的变化；改名时随介绍一起迁移历史。只涉及安装或仓库维护的更新，按相同格式记在 README 的「维护与更新」下。
- 记录面向使用者，不照抄提交信息，不把变更历史写进 `SKILL.md`。背景取自实际反馈或使用场景，未知原因不猜；只写实际验证过的结果，未经验证时说明如何复查。提交前核对本次涉及的 Skill、索引、示例、链接和更新记录是否一致。

每次更新使用以下格式：

```markdown
**YYYY-MM-DD · 简短主题**

- 背景：原来在什么场景下遇到了什么问题？
- 更新内容：这次新增、调整或移除了什么？
- 解决方式：具体改了哪条规则、哪个步骤或哪种处理方式？
- 使用影响：现在如何使用、结果有何不同，是否需要迁移或复查？
```

## 脚本约定

- 含中文提示的 shell 脚本用 `${var}` 展开变量：macOS 自带 bash 3.2 会把紧跟变量的多字节字符并入变量名。
