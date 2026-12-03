# Personal Skills

这个私有仓库用于维护我在日常写作和项目工作中反复使用的 skills。

文档入口在 [docs/README.md](docs/README.md)；当前状态与启用机制见 `docs/current/`。

## 管理约定

- 我自己写的 skill 放在本仓库的 `skills/<名称>/`。每个目录包含 `SKILL.md` 和运行所需的配套文件。
- 第三方 skill 不把内容提交进仓库。清单 `vendors.list` 记录「名称|仓库|锁定版本」，实体克隆在仓库外的 `_vendors/`；升级时只改清单里的版本号并重新跑 `scripts/link.sh apply`。
- 我按需启用 skill。在 `~/.agents/skills/<名称>` 建立指向原件的符号链接，Codex 和 Pi 都读这个目录。不使用 Claude Code，不为其建任何入口。
- 更新时只改仓库里的一份原件。移除 `~/.agents/skills/<名称>` 的链接就是撤下该 skill，仓库里的原件保留。

## 本地启用

不要手工建链接。入口统一由 `scripts/link.sh` 管理：它链接 `skills/` 下的自写 skill，并按 `vendors.list` 克隆、锁定版本、以整包方式链接第三方 skill。

```bash
./scripts/link.sh apply     # 建链接（可反复跑，幂等）
./scripts/link.sh list      # 查看入口和失效链接
./scripts/link.sh remove superpowers   # 撤下某个入口
```

默认落点：自写 skill 软链到 `~/.agents/skills/<目录名>`，第三方整包软链到 `~/.agents/skills/<vendor>`；克隆目录在 `~/Documents/project/_vendors/<vendor>`（仓库外，不进 git）。可用 `SKILLS_DIR`、`VENDORS_DIR` 覆盖。

验证：`./scripts/link.sh list` 应列出全部入口，且 `head -3 ~/.agents/skills/t5t-log/SKILL.md` 能读到 frontmatter。

使用方式：识别到任务时会自动加载；需要强制时手动输入 `/skill:<名称>`。

## 当前入口

| 入口 | 来源 | 版本 |
| --- | --- | --- |
| `project-docs` | 本仓库 `skills/project-docs` | 规范 v1.5 |
| `resume-structure` | 本仓库 `skills/resume-structure` | - |
| `resume-project` | 本仓库 `skills/resume-project` | - |
| `t5t-log` | 本仓库 `skills/t5t-log` | - |
| `superpowers`（整包 15 个 skill） | `github.com/obra/superpowers` | v7.0.2 |

版本只有一个：两个 harness 都从 `~/.agents/skills` 读同一份 v7.0.2。

`~/.codex/config.toml` 里已把插件市场的旧版本关掉（`[plugins."superpowers@openai-curated"] enabled = false`），避免同一批 skill 在不同版本间行为不一致。验证方式：

```bash
codex debug prompt-input "测试" | grep -o "superpowers:[a-z-]*" | sort -u   # 应列出 15 个，路径属于 r0 = ~/.agents/skills
```

## 已编写的 skills

- [整份技术简历](skills/resume-structure/SKILL.md)（`resume-structure`）：如「按平台工程师岗位重排我的简历，别让简介和工作经历重复」。
- [单个简历项目](skills/resume-project/SKILL.md)（`resume-project`）：如「读这个仓库和调用方，把我写的后端整理成一个简历项目，只用能核实的成果」。
- [T5T 日志编写](skills/t5t-log/SKILL.md)（`t5t-log`）
- [项目文档管理](skills/project-docs/SKILL.md)（`project-docs`）：current / changes / archive 三目录治理，`SKILL.md` 即规范正文，另含迁移步骤、AGENTS.md 片段和 `check-docs.sh` 校验脚本

## 计划编写的 skills

- 英语日记修正
- 时间方向盘编写
