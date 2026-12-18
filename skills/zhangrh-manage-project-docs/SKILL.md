---
name: zhangrh-manage-project-docs
description: Use when 需要按 current/changes/archive 三目录模型治理项目文档——首次建立文档体系、迁移已有文档、更新 docs/current、归档已结束的 spec/plan、或检查文档结构、命名与可信度问题。
disable-model-invocation: true
---

# 项目文档治理规范

## 目标

接手项目的人要能快速回答四件事：现在是什么状态、有哪些已经成立的事实和已作出的决定、正在做哪些变更、过去讨论和验证过什么。文档不替代代码、测试和 Git 历史，只负责提炼结论、提供入口。

## 核心模型

三个目录只管三种语义，其余交给 Git。

| 目录 | 只放 | 不放 |
| --- | --- | --- |
| current | 当前仍然有效的事实和决定 | 过程、被放弃的方案、排查日志、逐版本变化 |
| changes | 尚未结束的变更材料 | 已结束的材料 |
| archive | 已结束的过程：完成的 spec/plan、讨论、根因、验证结论 | 仍然是当前事实的结论；这些先提炼进 current |

```text
AGENTS.md
docs/README.md
docs/current/<topic>.md
docs/changes/YYYY-MM-DD-topic-spec.md  YYYY-MM-DD-topic-plan.md
docs/archive/YYYY-MM/YYYY-MM-DD-topic*.md
```

暂不处理多项目仓库里的子工程：规范和校验脚本只针对项目根目录下的 `docs/`。每项事实只在一个仓库保留权威来源，其他仓库放摘要和链接。

## 各目录怎么写

**current** 每份文档开头直接给当前结论，一段只讲一件事。过程、被放弃的方案、排查步骤和能从 Git 查到的逐版本变化不留在正文。命名用稳定的短词、不带日期，按能否形成独立可维护的当前结论定边界，不为凑模板建空文件。单份上限 300 行；超出时按边界拆分，不靠合并长段落规避。

**changes** 只存未结束的变更材料。规范不管要不要写 spec/plan，只规定写了就用同一日期和 topic。spec 说要改什么、为什么、范围和验收；plan 说怎么做、怎么验。Change 结束或取消后，材料移入 archive，不在 changes 留着。

**archive** 按 `YYYY-MM` 建一层，文件名带 `YYYY-MM-DD-` 且月份与目录一致，不再按 topic 或记录类型分更深。archive 不是当前事实来源，仍然有效的结论要提炼到 current。

命名统一为 `YYYY-MM-DD-topic[-spec|-plan].md`：日期是变更首次形成的日期，不是归档日期；topic 用简短可检索的 kebab-case。结构与命名由校验脚本检查，不必逐条背。

## 事实与决定的可信度

实现事实和有效决定分开判断，不要用同一条顺序。

- 判断当前实现、构建、发布或外部状态时，取证顺序是：当前代码、测试、构建和当次验证 > current 中的实现事实 > changes > archive > 未重新核验的旧描述。
- 判断已经生效的决定、契约或政策时，以 current 中明确记录且仍然有效的内容为准。代码只能证明当前实现，不会让决定自动失效。
- 两者冲突时，冲突本身就是要写进 current 的当前事实：保留有效决定，明确标注实现差距，当作缺陷处理，修复方案留在 changes。
- 不凭决定或计划推断实现，也不凭实现推断决定已失效；发布、App Store、TestFlight、生产服务这类会变的状态要标验证日期。
- 用户在本轮确认的才算已作出的决定；提议、推测和未确认方案不写成有效决定。

## 生命周期

变更改完并验证后：先把最终事实和有效决定提炼进 current，再把已有的 spec/plan 移入 `archive/YYYY-MM`，最后修内部链接。先归档会留下当前事实缺失的窗口。

Change 被取消：在材料里写明取消结论和原因，更新受影响的 current，再归档。

讨论或调查结束：整理成 `archive/YYYY-MM/YYYY-MM-DD-topic.md`；有仍然有效的结论就同步进 current，不把讨论全文贴进 current。

## 迁移与项目规则

| 要做的事 | 读哪个文件 |
| --- | --- |
| 首次采用本规范，或迁移已有文档 | `references/migration.md` |
| 目标项目的 `AGENTS.md` 缺文档规则，或要更新 | `references/agents-rules.md` |

## 校验与交付

```bash
bash scripts/check-docs.sh <项目根目录>
```

脚本检查目录结构、命名、archive 月份目录、current 行数和疑似凭据，有 ERROR 时退出码为 1。直接放在 `docs/archive/` 根下的文件不检查，也不报错。脚本不判断内容：事实与决定是否分开、current 是否混入过程、外部状态是否标注验证日期，按上述「各目录怎么写」和「可信度」两节核对。

交付时报告三项：改动了哪些文件；哪些内容出自你的判断、需要用户确认；脚本的输出结果。纯格式或注释改动不需要更新 current。

```text
current 说明现在，changes 推动下一次改变，archive 保存已经结束的过程，Git 保存每个文件如何变化。
```
