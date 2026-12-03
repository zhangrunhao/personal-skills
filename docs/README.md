# 文档入口

本仓库按 current / changes / archive 三目录管理文档，规范见 `project-docs` skill。

- `current/`：当前仍然有效的事实和决定。读现状从这里开始。
- `changes/`：尚未结束的变更材料，扁平存放，命名 `YYYY-MM-DD-topic-spec.md` / `-plan.md`。
- `archive/`：已结束的讨论、方案和历史材料，按 `YYYY-MM` 建一层目录，文件日期前七位与月份目录一致。

## 当前文档

- [skill 入口与启用机制](current/skill-entry.md)：`~/.agents/skills` 的链接方式、`scripts/link.sh` 的行为、第三方版本锁定。
- [skill 清单与边界](current/skill-catalog.md)：每个 skill 回答什么问题、边界在哪、配套文件是什么。

## 现有 Change

- 简历写作：[设计](changes/2026-12-03-resume-skills-spec.md) · [计划](changes/2026-12-03-resume-skills-plan.md)。

## 维护流程

1. 改动前先读 `AGENTS.md`、本文件和相关的 `current/` 文档。
2. 变更进行中产生的 spec/plan 放 `changes/`。
3. 变更完成后先更新 `current/`，再把材料移入 `archive/YYYY-MM/`。
4. 交付前运行 `bash skills/project-docs/scripts/check-docs.sh .`，确认无 error。
