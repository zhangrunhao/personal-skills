# Personal Skills

这个仓库保存我自己写的 skill 原件，并按清单锁定第三方 skill。真正被模型读取的入口是 `~/.agents/skills`，本仓库不是运行入口，只放原件和维护脚本。

```
skills/<名称>/SKILL.md   自己写的 skill 原件，可以带脚本或参考文件
vendors.list             第三方清单，每行「名称|仓库|锁定版本」
scripts/link.sh          建、查看、撤下 ~/.agents/skills 里的入口
```

## 两类 skill

| | 自己写的 | 第三方 |
| --- | --- | --- |
| 内容 | 放在本仓库 `skills/` | 不进本仓库，只记一行清单 |
| 实体位置 | `skills/<名称>/` | 仓库外 `~/Documents/project/_vendors/<名称>` |
| 升级 | 直接改原件 | 只改 `vendors.list` 的版本号，再跑 `link.sh apply` |
| 入口 | `~/.agents/skills/<名称>` 指向原件 | `~/.agents/skills/<名称>` 指向整包 `skills/` 目录 |

第三方工作区不要手改，下次 `apply` 会把它切回锁定版本。目前只有 `superpowers`（`github.com/obra/superpowers`，锁定 v7.0.2，整包 15 个 skill）。只用 Codex 和 Pi，不使用 Claude Code。

## 写一个个人 skill

写 skill 是写作，不是软件开发。默认走这条最短路径：

1. 素材来自一份自己用顺手的方法文档，或最近一次真实使用里不满意的地方。
2. 只写一个 `SKILL.md`：frontmatter 两行（`name`、`description`）+ 正文。`description` 只写什么时候该用它，不概括里面的流程。
3. 直接提交。不写 spec 和 plan，不开分支，不跑基线对照，不为它调用 superpowers 的任何 skill。
4. 下次真实使用时看哪里不对，一次只改那一处，再提交。

值得写成 skill 的，是反复出现、判断靠经验的工作。一次性的做法不建 skill；能机械检查的写成脚本，不写成说明。

## 启用

```bash
./scripts/link.sh apply            # 建全部入口，幂等，可反复跑
./scripts/link.sh list             # 查看入口和失效链接
./scripts/link.sh remove <名称>     # 撤下某个入口，仓库原件保留
```

默认落点：自写 skill 软链到 `~/.agents/skills/<目录名>`，第三方整包软链到 `~/.agents/skills/<vendor>`；克隆目录可用 `VENDORS_DIR`、`SKILLS_DIR` 覆盖。

## 当前 skill

| skill | 做什么 |
| --- | --- |
| `t5t-log` | 把当周的日程、每日总结和项目更新整理成可提交的《智能平台-T5T》。只输出正文，不代提交。 |
| `project-docs` | 按 current / changes / archive 三目录模型建立、迁移和维护某个项目的文档，附结构校验脚本。 |
| `resume-structure` | 整份中文技术简历的栏目与取舍，也可只改一栏。 |
| `resume-project` | 从实际调用入口、实现和运行记录核对一个项目，写一条简历经历。 |
| `video-transcript-reading` | 把英文视频字幕整理成带时间戳和音标、能跟着原片朗读的精读稿。 |
| `requirement-code-count` | 统计一个需求分支相对主干新增的代码行数，按业务、测试、文档分类，附统计脚本。 |
| `english-diary-correction` | 批改英语日记和日常英文表达：初稿逐句看，改稿只看剩余或新增问题，明确要求总结时才整理朗读版。 |
| `life-steering-event` | 把一次守住基本盘或偏航的经历整理成方向盘事件：八个字段用于速览，独立的事实正文按时间顺序保留经过。要求写入时用 `ntn` 写进 Notion 的 `Steering Events` 库。 |
| `grill-me` | 在 Pi 中用 `/skill:grill-me <想法或决定>` 手动发起分轮追问，逐题给出建议，区分已做的选择与待验证的假设。只在对话里总结。 |
| `superpowers` | 第三方整包：构思、计划、TDD、调试、评审等开发流程。 |
