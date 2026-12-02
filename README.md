# Personal Skills

这个私有仓库用于维护我在日常写作和项目工作中反复使用的 skills。

## 管理约定

- 我自己写的 skill 放在本仓库的 `skills/<名称>/`。每个目录包含 `SKILL.md` 和运行所需的配套文件。
- 第三方 skill 不把内容提交进仓库。引入时记录来源仓库、锁定版本和启用范围，实体 clone 到仓库外，再把 skill 目录链接到 `~/.agents/skills`；升级只改锁定的版本号并提交这份记录。
- 我按需启用 skill。在 `~/.agents/skills/<名称>` 建立指向原件的符号链接，Codex 和 Pi 都读这个目录。不使用 Claude Code，不为其建任何入口。
- 更新时只改仓库里的一份原件。移除 `~/.agents/skills/<名称>` 的链接就是撤下该 skill，仓库里的原件保留。

## 本地启用

只建链接，不复制文件；仓库里的原件是唯一改动点。

```bash
mkdir -p ~/.agents/skills
ln -sfn ~/Documents/project/personal-skills/skills/t5t-log ~/.agents/skills/t5t-log
```

验证：`ls -l ~/.agents/skills` 应看到指向仓库的链接，且 `head -3 ~/.agents/skills/t5t-log/SKILL.md` 能读到 frontmatter。

使用方式：识别到任务时会自动加载；需要强制时手动输入 `/skill:t5t-log`。

撤下入口：

```bash
rm ~/.agents/skills/t5t-log   # 仓库原件保留，重新建链接即可恢复
```

## 已编写的 skills

- [T5T 日志编写](skills/t5t-log/SKILL.md)（`t5t-log`）

## 计划编写的 skills

- 项目文档管理
- 英语日记修正
- 简历项目编写
- 时间方向盘编写
