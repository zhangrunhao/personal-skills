# Personal Skills

这个私有仓库用于维护我在日常写作和项目工作中反复使用的 skills。

## 管理约定

- 我自己写的 skill 和我选用的第三方独立 skill 都放在本仓库的 `skills/<名称>/`。每个目录包含 `SKILL.md` 和运行所需的配套文件。引入第三方 skill 时，记录原仓库地址和采用的版本或提交号。
- 我按需启用 skill。给 Codex 使用时，在 `~/.agents/skills/<名称>` 建立指向仓库原件的符号链接。也给本机 Claude Code 使用时，再从 `~/.claude/skills/<名称>` 链接到这条入口。
- 更新时只改仓库里的一份原件。移除 Claude Code 的链接可以单独撤下它的入口。移除 `~/.agents/skills/<名称>` 的链接可以同时撤下两个入口，仓库里的原件仍然保留。

## 本地启用

只建链接，不复制文件；仓库里的原件是唯一改动点。

```bash
mkdir -p ~/.agents/skills ~/.claude/skills

# 1) 给 Codex 和 Pi 用（两者都会读 ~/.agents/skills）
ln -sfn ~/Documents/project/personal-skills/skills/t5t-log ~/.agents/skills/t5t-log

# 2) 再给本机 Claude Code 用（指向上面那条入口）
ln -sfn ~/.agents/skills/t5t-log ~/.claude/skills/t5t-log
```

验证：`ls -l ~/.agents/skills ~/.claude/skills` 应看到指向仓库的链接，且 `head -3 ~/.agents/skills/t5t-log/SKILL.md` 能读到 frontmatter。

使用方式：识别到任务时会自动加载；需要强制时手动输入 `/skill:t5t-log`。

撤下某个入口：

```bash
rm ~/.claude/skills/t5t-log    # 只撤 Claude Code
rm ~/.agents/skills/t5t-log    # 同时撤 Codex 和 Pi，仓库原件保留
```

## 已编写的 skills

- [T5T 日志编写](skills/t5t-log/SKILL.md)（`t5t-log`）

## 计划编写的 skills

- 项目文档管理
- 英语日记修正
- 简历项目编写
- 时间方向盘编写
