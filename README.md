# zhangrh-agent-skills

我在 Pi 和 Codex 里用的一组 Agent Skills。写博客、改简历、算代码量、练英语，有些事做过几次以后，我发现每次都要跟 Agent 解释同样的问题。

比如，改完英文日记再发一遍，我只想看还有哪里不对。写技术简历时，我更想知道一段代码里有什么值得面试官追问，而不是把 README 换个说法抄一遍。

我把这些要求写成了下面 9 个 Skill。点左边的任务看介绍和用法，点右边的名称看完整指令。

[快速开始](#快速开始) · [自写 Skill](#自写-skill) · [第三方 Skill](#第三方-skill) · [安装与迁移](#安装与迁移) · [维护与更新](#维护与更新)

| 我想做什么 | Skill 原文 |
| --- | --- |
| [把一次排查或讨论写成博客](#写个人博客) | [`zhangrh-write-blog`](./skills/zhangrh-write-blog/SKILL.md) |
| [从一周的零散记录里提炼工作周报](#写-t5t-周报) | [`zhangrh-write-t5t-log`](./skills/zhangrh-write-t5t-log/SKILL.md) |
| [按目标岗位取舍、重排整份简历](#梳理整份技术简历) | [`zhangrh-structure-resume`](./skills/zhangrh-structure-resume/SKILL.md) |
| [从代码和实际分工里写出一个项目的价值](#写一段简历项目经历) | [`zhangrh-write-resume-project`](./skills/zhangrh-write-resume-project/SKILL.md) |
| [分清项目文档里哪些结论现在还有效](#整理项目文档) | [`zhangrh-manage-project-docs`](./skills/zhangrh-manage-project-docs/SKILL.md) |
| [分别统计业务代码、测试和文档的新增行数](#统计需求代码量) | [`zhangrh-count-code`](./skills/zhangrh-count-code/SKILL.md) |
| [批改英语日记，复查自己改过的句子](#批改英语日记) | [`zhangrh-correct-english-diary`](./skills/zhangrh-correct-english-diary/SKILL.md) |
| [把英文字幕整理成能跟着原片朗读的稿子](#整理英文视频精读稿) | [`zhangrh-prepare-video-transcript`](./skills/zhangrh-prepare-video-transcript/SKILL.md) |
| [记录一次具体的选择和结果，留给以后复盘](#记录人生方向盘事件) | [`zhangrh-record-steering-event`](./skills/zhangrh-record-steering-event/SKILL.md) |

## 快速开始

需要 Git、Bash 和支持 Agent Skills 的客户端。以下是我在 macOS 上使用的方式。安装前建议先看[链接脚本](scripts/link.sh)和[第三方清单](vendors.list)：`apply` 会下载第三方仓库，并在 `~/.agents/skills/` 下创建或更新同名软链接。

```bash
git clone https://github.com/zhangrunhao/zhangrh-agent-skills.git
cd zhangrh-agent-skills
./scripts/link.sh apply
./scripts/link.sh list
```

**Pi**：在已打开的会话中先运行 `/reload`，再用 `/skill:名称` 调用：

```text
/skill:zhangrh-correct-english-diary 我想说“我昨天忘了带钥匙”，I forgot to bring my keys yesterday. 自然吗？
```

**Codex**：输入 `$` 选择同一个 Skill：

```text
$zhangrh-correct-english-diary 我想说“我昨天忘了带钥匙”，I forgot to bring my keys yesterday. 自然吗？
```

下面的示例都用 Pi 语法。涉及分支、文件、字幕或工作记录时，请换成自己的材料。只有读写 Notion 的场景需要另外配置 `ntn` 和相应页面权限。

## 自写 Skill

### 写个人博客

一段排查对话里，最后一句通常是解决办法，但真正值得记下来的可能是：为什么第一次看起来修好了，换个环境又不行？

把对话、报错、代码或草稿交给它。它会保留你的追问、试过的办法和实际结果，区分亲手验证过的结论与 Agent 给出的建议。整篇交付为带标题、摘要和正文的 Markdown，不代发布。想看它怎么判断哪些话该留，可以读[写作对照样例](skills/zhangrh-write-blog/references/contrasts.md)。

```text
/skill:zhangrh-write-blog 把刚才的排查过程写成博客。保留第一次误判的原因，没验证的部分先别下结论。
```

### 写 T5T 周报

同一个需求周一讨论、周三提测、周五又发现问题，按天复制就成了三条进度。这个 Skill 把它们合成一件事，写清本周发生了什么变化、还有什么风险、需要谁支持。

可以给日程、每日总结、项目记录或现有草稿。它按业务主题核对进展，过滤个人事项，输出可粘贴到钉钉「日志」的五栏纯文本，不代提交。默认使用我的项目范围和周报格式，换团队时可在请求里指定范围。

```text
/skill:zhangrh-write-t5t-log 根据下面的日程和每日总结写本周 T5T。提测和上线分开写，保留还没解决的卡点。
```

### 梳理整份技术简历

项目很多，哪两个应该放在第一页？个人简介、工作经历和项目经历都在讲同一套发布系统，应该删哪段？

给出目标岗位和现有简历，它会先判断每个项目能证明什么，再安排顺序和篇幅。简介写能力范围，工作经历写长期职责，具体的技术取舍和结果留给项目。可以只看结构，也可以要一版完整投递稿。

```text
/skill:zhangrh-structure-resume 目标是 AI 全栈工程师。帮我重排下面五个项目，指出简介和工作经历里重复的内容，先不改原稿。
```

### 写一段简历项目经历

适合已经选好项目，但写出来像功能清单的时候。比如「做了自动化发布」，更值得追问的是：预发环境又更新了，怎么保证生产发布的还是验收过的版本？

给出岗位、项目旧稿和允许查看的仓库。它会从实际调用路径、实现和交付记录中找技术决策，区分个人责任、团队成果和 AI 辅助实现。项目取证只读；审查时给问题和改法，明确要求写回才更新指定的简历内容。

```text
/skill:zhangrh-write-resume-project 阅读当前仓库的发布流程，面向后端岗位写一段项目经历。重点看重试和版本一致性，先给我看草稿。
```

### 整理项目文档

同一个接口在三份方案里有三种写法。接手的人需要知道哪一版正在使用，哪一版还在讨论，以及当初为什么放弃另一版。

它把现行事实和决定放到 `docs/current/`，进行中的变更放到 `docs/changes/`，结束的材料按月放到 `docs/archive/`。附带的[检查脚本](skills/zhangrh-manage-project-docs/scripts/check-docs.sh)负责检查目录、命名和行数等机械规则；文档内容是否仍成立，还要对照项目核实。

```text
/skill:zhangrh-manage-project-docs 检查当前项目根目录的 docs，列出过期结论、未归档的方案和失效入口，先不要移动文件。
```

### 统计需求代码量

需求分支开发到一半，主干又合入了别人的改动。直接比较两个分支的最新版本，容易把别人的工作也算进来。

它先找需求分支和合适的基线，再用[统计脚本](skills/zhangrh-count-code/scripts/count.sh)从分叉点计算新增行，分别列出业务、测试、文档和总计。默认含注释和空行，删除行单列；已合并、压缩合并或依赖其他分支时会调整比较范围。

```text
/skill:zhangrh-count-code 统计 feature/order-export 相对 main 新增的代码量。生成文件排除，告诉我统计从哪个提交算起。
```

### 批改英语日记

第一遍逐句批改，解释语法、用词和表达习惯。自己改完再发回来时，只看还没改好或新出现的问题，不把已经正确的句子再讲一遍。

明确要求总结时，才整理出练习重点、值得朗读的一句话和自然版全文。也可以只问一句英文在某个工作或生活场景里是否合适。

```text
/skill:zhangrh-correct-english-diary 这是昨天那篇日记的第二稿，只看剩下的问题，先别帮我重写全文。
```

### 整理英文视频精读稿

想跟着原片读，一行一行的字幕不容易断句，普通摘要又对不上原话。给出视频链接或带时间轴的字幕，它会按主题分段，保留原句顺序，给易读错的词标英式音标。

有完整字幕时，交付带段首跳转链接的 Markdown、方便跟读的纯文本和原始 VTT/SRT。没有时间轴时不猜时间戳。

```text
/skill:zhangrh-prepare-video-transcript 按我提供的视频链接和英文 VTT 整理精读稿。每段能跳回原片，核对有没有漏句。
```

### 记录人生方向盘事件

我用它记一件具体的事：当时遇到了什么诱因，我做了什么，最后有没有守住自己在意的边界。同一次聚餐，记的是戒烟还是饮食，判断结果可能完全不同。

它给出八个速览字段和一段第一人称事实正文。说「记录一次」只会在对话里成稿；明确要求写入时，才通过 `ntn` 查找自己的 `Steering Events` 数据库并核对是否重复。

```text
/skill:zhangrh-record-steering-event 聚餐时有人递烟，我拒绝了，但晚饭吃多了。这次只记录戒烟这件事，先给我看正文。
```

## 第三方 Skill

上游代码和素材保存在仓库外，版本以 [vendors.list](vendors.list) 为准。下列介绍说明我接入了哪些入口，不替代上游使用说明。

### huashu-design

[花叔设计](https://github.com/alchaincyf/huashu-design/tree/v3.5.0) 可以把已有材料做成视觉原型、演示文稿、信息图或图文卡片。仓库内只有一个[手动入口](skills/huashu-design/SKILL.md)，明确调用后才读取上游指令。调用付费服务或向外部发送非公开素材前需确认。

```text
/skill:huashu-design 把下面的公开文章做成三张图文卡片，先确认每张卡片要讲什么。
```

### grill-me

[手动发起追问](https://github.com/mattpocock/skills/tree/0cf239c83ccd814b53e8d526dd7bef0e9a49aca3/skills/productivity/grill-me)。适合有了初步方案、想先找漏洞再动手时使用。它把任务转给 `grilling`；如果客户端不支持这种转交，直接用下一节的命令。

```text
/skill:grill-me 我准备把两个发布系统合并。先追问我的前提和回滚边界，不要开始实施。
```

### grilling

[分轮追问](https://github.com/mattpocock/skills/tree/0cf239c83ccd814b53e8d526dd7bef0e9a49aca3/skills/productivity/grilling)是实际的访谈流程，也可由模型按需选用。它先问不依赖其他答案的问题，每题给一个建议，再根据回答继续下一轮。

```text
/skill:grilling 帮我检查这个离线同步方案，先从多端同时修改一条记录时如何处理开始。
```

### Superpowers

[Superpowers](https://github.com/obra/superpowers/tree/v7.0.2/skills) 涵盖需求讨论、实现、调试、评审和交付。`superpowers` 是整包的入口目录，调用时用包内的具体名称。是否执行某个流程、能否委派任务，仍取决于客户端能力、项目约定和用户授权。

<details>
<summary>展开查看包内 15 个 Skill 的用途和调用示例</summary>

#### using-superpowers

识别当前任务可能用到的 Skill，说明它们的使用顺序。示例：`/skill:using-superpowers 先判断这次排查需要哪些流程。`

#### brainstorming

在实现前讨论需求、约束和候选方案。示例：`/skill:brainstorming 帮我理清批量导出的需求和验收条件。`

#### writing-plans

把已确认的设计拆成可执行、可验证的步骤。示例：`/skill:writing-plans 根据这份规格拆分导出任务。`

#### executing-plans

按已批准的计划逐项实施并检查结果。示例：`/skill:executing-plans 在当前会话执行已确认的导出计划。`

#### using-git-worktrees

用独立工作区隔离改动，避免影响手头未完成的工作。示例：`/skill:using-git-worktrees 为这次功能开发准备隔离工作区。`

#### test-driven-development

先用失败测试描述期望行为，再实现并回归。示例：`/skill:test-driven-development 给导出任务补上重复提交保护。`

#### systematic-debugging

复现问题，沿调用链查找根因，再验证修复。示例：`/skill:systematic-debugging 查一下为什么第二次导出会缺数据。`

#### dispatching-parallel-agents

把互不依赖的问题分给不同 Agent 并行调查。示例：`/skill:dispatching-parallel-agents 分别查两个独立模块的测试失败。`

#### subagent-driven-development

按计划逐项委派实现，并分别检查规格符合性和代码质量。示例：`/skill:subagent-driven-development 用子 Agent 执行这份已确认的计划。`

#### requesting-code-review

围绕需求和实际改动发起代码审查。示例：`/skill:requesting-code-review 合并前请审查导出流程的改动。`

#### receiving-code-review

先核实评审意见是否成立，再决定如何修改。示例：`/skill:receiving-code-review 核对这条关于并发写入的评审意见。`

#### verification-before-completion

交付前运行能证明结果的检查，区分已验证项和未知项。示例：`/skill:verification-before-completion 确认修复覆盖了原来的失败场景。`

#### finishing-a-development-branch

在验证通过后比较合并、提 PR 或保留分支等选项。示例：`/skill:finishing-a-development-branch 列出这个分支可以怎样收尾。`

#### diagnosing-superpowers

回看 Superpowers 会话，找出重复劳动或流程遗漏的原因。示例：`/skill:diagnosing-superpowers 看看这次为什么重复执行了同一个步骤。`

#### writing-skills

用具体场景验证 Skill 的触发和执行效果。示例：`/skill:writing-skills 检查这个 Skill 在边界场景下的表现。` 本仓库的自写 Skill 按[本仓库约定](AGENTS.md)直接维护。

</details>

## 安装与迁移

仓库里的 `skills/<名称>/SKILL.md` 是原件，客户端从 `~/.agents/skills/` 下的链接读取。保留仓库目录，移动或改名后从新目录重新运行 `./scripts/link.sh apply`。

| 操作 | 用法 |
| --- | --- |
| 查看入口、实际路径和失效链接 | `./scripts/link.sh list` |
| 撤下一个已确认属于本仓库的软链接 | `./scripts/link.sh remove 名称`，不删除仓库原件；再次 `apply` 会恢复仍在清单中的入口 |
| 改变入口目录 | 用 `SKILLS_DIR` 指定，客户端也要能发现这个目录 |
| 改变第三方仓库位置 | 用 `VENDORS_DIR` 指定，默认是 `~/Documents/project/_vendors`；使用花叔设计时，启动客户端也要提供相同的值 |

从旧命名迁移时，`apply` 不会自动清理已经改名的旧入口。先用 `list` 核对新入口和旧链接的目标，再逐个 `remove` 旧链接。不要用这个命令删除来源不明的同名文件。

第三方仓库由脚本切换到清单锁定的版本，不直接改 `_vendors` 里的文件。升级时更新清单，再执行 `apply`。如果 Codex 已通过本仓库加载 Superpowers，请避免再启用同一套插件。

## 维护与更新

自写 Skill 使用 `zhangrh-<动词原形>-<操作对象>` 命名，目录名与 `SKILL.md` 的 `name` 一致。第三方保留原名。具体维护规则见 [AGENTS.md](AGENTS.md)。

每个 Skill 首版只写介绍与示例。从下一次更新开始，在对应介绍下按日期倒序记录**遇到了什么问题、更新了什么、怎么解决、使用时有什么变化**。只涉及安装或仓库维护的更新记在本节。
