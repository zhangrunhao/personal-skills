# AGENTS.md

本仓库保存自写 skill 的原件，并按清单链接第三方来源。运行入口在 `~/.agents/skills`，不是本仓库。仓库情况见 `README.md`，这是这里唯一的说明文件，不建 `docs/` 目录。

## 管理规则

- 自写 skill 放 `skills/<名称>/`，目录名与 `SKILL.md` 的 `name` 字段一致。新建自写 skill 用 `zhangrh-<动词原形>-<操作对象>`，采用小写 kebab-case，例如 `zhangrh-write-resume-project`。第三方 skill 保留原名。
- 新增或修改 skill 后运行 `./scripts/link.sh apply`，让 `~/.agents/skills` 与仓库一致；不要手工建链接。
- 第三方 skill 内容不进本仓库：只在 `vendors.list` 增加一行 `名称|仓库|锁定版本`，实体克隆到仓库外 `_vendors/`。
- 第三方升级只改 `vendors.list` 里的版本号，然后重跑 `link.sh apply`，不要直接改 `_vendors/` 里的工作区。
- `~/.codex/config.toml` 中 `[plugins."superpowers@openai-curated"]` 保持 `enabled = false`，避免与链接版本重复。
- 不使用 Claude Code，不为 `~/.claude/skills` 建任何入口。

## 写个人 skill

- 写或改 skill 是写作，不是软件开发。不调用 superpowers 的任何 skill，包括 `using-superpowers`、`brainstorming`、`writing-skills`、`writing-plans`、`test-driven-development` 和各类 review。
- 直接改 `SKILL.md`。不写 spec 和 plan，不开分支，不派子代理做对照测试。
- 改动依据来自真实使用中的不满意，一次只改对应的那一处。

## 脚本约定

- 含中文提示的 shell 脚本用 `${var}` 展开变量：macOS 自带 bash 3.2 会把紧跟变量的多字节字符并入变量名。
