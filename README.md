# zhangrh-agent-skills

这个仓库保存我自己写的 skill 原件，并按清单锁定第三方 skill。真正被模型读取的入口是 `~/.agents/skills`，本仓库不是运行入口，只放原件和维护脚本。

```text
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
| 入口 | `~/.agents/skills/<名称>` 指向原件 | 整包链接或按 skill 单独链接 |

第三方工作区不要手改，下次 `apply` 会把它切回 `vendors.list` 锁定的版本。只用 Codex 和 Pi，不使用 Claude Code。

- `superpowers`：整包链接到 `~/.agents/skills/superpowers`。
- [huashu-design](https://github.com/alchaincyf/huashu-design)：上游原件和素材保留在 `_vendors/huashu-design`，只链接同名的本地手动入口。若自定义 `VENDORS_DIR`，启动 Pi 时也要提供相同的值。
- [mattpocock/skills](https://github.com/mattpocock/skills)：只链接 `skills/productivity/` 下的 `grill-me` 和 `grilling`，保留官方英文原文。`grill-me` 是手动入口，`grilling` 是可被模型自动选用的追问指令。

## 写一个个人 skill

写 skill 是写作，不是软件开发。默认走这条最短路径：

1. 素材来自一份自己用顺手的方法文档，或最近一次真实使用里不满意的地方。
2. 自写 skill 按 `zhangrh-<动词原形>-<操作对象>` 命名，目录名与 `name` 一致。只写一个 `SKILL.md`：frontmatter 两行（`name`、`description`）+ 正文。`description` 只写什么时候该用它，不概括里面的流程。
3. 直接提交。不写 spec 和 plan，不开分支，不跑基线对照，不为它调用 superpowers 的任何 skill。
4. 下次真实使用时看哪里不对，一次只改那一处，再提交。

值得写成 skill 的，是反复出现、判断靠经验的工作。一次性的做法不建 skill；能机械检查的写成脚本，不写成说明。

## 启用

```bash
./scripts/link.sh apply            # 建全部入口，幂等，可反复跑
./scripts/link.sh list             # 查看入口和失效链接
./scripts/link.sh remove <名称>     # 撤下某个入口，仓库原件保留
```

`VENDORS_DIR` 可覆盖克隆目录，`SKILLS_DIR` 可覆盖入口目录。`remove` 使用 `list` 中的入口名称，下一次 `apply` 会恢复清单里的入口。

## 当前 skill

| skill | 做什么 |
| --- | --- |
| `zhangrh-write-blog` | 按张润昊的口吻写或修改中文博客，保留实际尝试、代码示例和个人判断。Pi 中用 `/skill:zhangrh-write-blog 把刚才的排查过程写成博客`。 |
| `zhangrh-write-t5t-log` | 把当周的日程、每日总结和项目更新整理成可提交的《智能平台-T5T》。只输出正文，不代提交。 |
| `zhangrh-manage-project-docs` | 按 current / changes / archive 三目录模型建立、迁移和维护某个项目的文档，附结构校验脚本。 |
| `zhangrh-structure-resume` | 整份中文技术简历的栏目与取舍，也可只改一栏。 |
| `zhangrh-write-resume-project` | 从实际调用入口、实现和运行记录核对一个项目，写一条简历经历。 |
| `zhangrh-prepare-video-transcript` | 把英文视频字幕整理成带时间戳和音标、能跟着原片朗读的精读稿。 |
| `zhangrh-count-code` | 统计一个需求分支相对主干新增的代码行数，按业务、测试、文档分类，附统计脚本。 |
| `zhangrh-correct-english-diary` | 批改英语日记和日常英文表达：初稿逐句看，改稿只看剩余或新增问题，明确要求总结时才整理朗读版。 |
| `zhangrh-record-steering-event` | 把一次守住基本盘或偏航的经历整理成方向盘事件：八个字段用于速览，独立的事实正文按时间顺序保留经过。要求写入时用 `ntn` 写进 Notion 的 `Steering Events` 库。 |
| `grill-me` / `grilling` | 第三方：分轮追问计划或决策。Pi 中用 `/skill:grill-me <主题>`；若无法调用原文中的 `Skill` 工具，可直接用 `/skill:grilling <主题>`。 |
| `superpowers` | 第三方整包：构思、计划、TDD、调试、评审等开发流程。 |
| `huashu-design` | 仅手动调用：`/skill:huashu-design 为这篇文章设计小红书封面`。 |
