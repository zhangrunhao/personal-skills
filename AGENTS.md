# AGENTS.md

本仓库保存自写 skill 的原件，并按清单链接第三方来源。运行入口在 `~/.agents/skills`，不是本仓库。仓库情况见 `README.md`，这是这里唯一的说明文件，不建 `docs/` 目录。

## 管理规则

- 自写 skill 放 `skills/<名称>/`，目录名与 `SKILL.md` 的 `name` 字段一致。新建自写 skill 用 `zhangrh-<动词原形>-<操作对象>`，采用小写 kebab-case，例如 `zhangrh-write-resume-project`。第三方 skill 保留原名。
- 新增或修改 skill 后运行 `./scripts/link.sh apply`，让 `~/.agents/skills` 与仓库一致；不要手工建链接。
- 第三方 skill 的上游内容不进本仓库。在 `vendors.list` 登记 `名称|仓库|锁定版本`，实体克隆到仓库外 `_vendors/`；需要控制触发方式时可保留同名的本地入口。
- 第三方升级在 `vendors.list` 调整锁定版本，重跑 `./scripts/link.sh apply` 并同步 README 中的上游链接与更新记录，不直接改 `_vendors/` 里的工作区。
- `~/.codex/config.toml` 中 `[plugins."superpowers@openai-curated"]` 保持 `enabled = false`，避免与链接版本重复。
- 不使用 Claude Code，不为 `~/.claude/skills` 建任何入口。

## 写个人 skill

- 写或改 skill 是写作，不是软件开发。不调用 superpowers 的任何 skill，包括 `using-superpowers`、`brainstorming`、`writing-skills`、`writing-plans`、`test-driven-development` 和各类 review。
- 直接改 `SKILL.md`，同步维护根目录 `README.md` 中对应的介绍和更新记录。不写 spec 和 plan，不开分支，不派子代理做对照测试。
- 改动依据来自真实使用中的不满意，一次只改对应的那一处。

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
