# AGENTS.md

本仓库是私有 skills 仓库：保存自写 skill 的原件，并按清单链接第三方来源。运行入口在 `~/.agents/skills`，不是本仓库。

## 文档治理

- 将 `docs/current` 作为当前项目事实和有效决定的简洁来源。
- 保持 current 文档简洁并适合人类阅读；事实和决定必须清晰、准确、可靠并且明确区分。
- 仅对单份 current 文档设置 300 行上限；超过 300 行时，应根据 current 文档边界原则考虑如何合理拆分，不得通过合并长段落规避限制。该限制不得用于 changes 或 archive 中的 spec、plan 及其他材料。
- current 文件名应简短清晰，使用常见、易懂的单词，不使用日期、复杂单词、冗长组合或不必要的缩写。
- 将未结束变更的 spec 和 plan 以扁平文件形式保存在 `docs/changes`，命名 `YYYY-MM-DD-topic-spec.md`、`YYYY-MM-DD-topic-plan.md`。
- 变更实施并验证后，先更新受影响的 `docs/current` 文件，再将其 spec 和 plan 移入与文件名日期对应的 `docs/archive/YYYY-MM` 目录。
- 将已完成的讨论、调查、根本原因、历史验证、被替代文档及其他已结束记录，保存为对应 `docs/archive/YYYY-MM` 月份目录中的带日期文件。
- archive 月份目录应与其中每个文件名的日期前七位一致，并且仅在需要时创建；不要按 topic 或记录类型建立更深层目录。
- 不得在文档中保存密码、私钥、Token、AccessKey、数据库凭据或 `.env` 实际值。
- 判断实现事实时，以当前代码、测试、构建和当次验证为准。
- 将 `docs/current` 中记录的有效决定、契约和政策作为规范性来源。
- 实现与有效决定冲突时，将冲突视为缺陷，并明确记录该决定和实现差距。
- 除非在当前任务中完成验证，否则不得将变化中的外部状态表述为当前状态；应标注最后验证日期或标记为未验证。

## 本仓库特定规则

- 新增或修改 skill 后运行 `./scripts/link.sh apply`，让 `~/.agents/skills` 与仓库一致；不要手工建链接。
- 自写 skill 放 `skills/<名称>/`，名称用小写 kebab-case，与 `SKILL.md` 的 `name` 字段一致。
- 第三方 skill 内容不进本仓库：只在 `vendors.list` 增加一行 `名称|仓库|锁定版本`，实体克隆到仓库外 `_vendors/`。
- 第三方升级只改 `vendors.list` 里的版本号，然后重跑 `link.sh apply`，不要直接改 `_vendors/` 里的工作区。
- `~/.codex/config.toml` 中 `[plugins."superpowers@openai-curated"]` 保持 `enabled = false`，避免与链接版本重复。
- 不使用 Claude Code，不为 `~/.claude/skills` 建任何入口。
- 含中文提示的 shell 脚本用 `${var}` 展开变量：macOS 自带 bash 3.2 会把紧跟变量的多字节字符并入变量名。
- 交付前运行 `bash skills/project-docs/scripts/check-docs.sh .`，确认无 error。
