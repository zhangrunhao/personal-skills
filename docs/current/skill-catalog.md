# skill 清单与边界

最后验证：2026-12-03（对照各 `SKILL.md` 与 `scripts/link.sh list` 的入口核对）

## 结论

仓库当前有 2 个自写 skill、1 个第三方来源。自写 skill 只解决"反复出现且判断依赖经验"的工作，一次性的做法不建 skill。

## 自写 skill

### t5t-log

周报提炼：把当周公司项目更新、日程和每日总结整理成可提交到钉钉的《智能平台-T5T》。
边界：只输出正文，不代提交；排除个人事项；区分事实、判断和计划，不编造成效。
形态：单文件 `SKILL.md`，正文是《智能平台 T5T 日志编写方法》全文（含判断表和提炼示例），输出模板为纯文本；无配套文件。

### project-docs

项目文档治理：按 current / changes / archive 三目录模型建立、迁移、维护和审查某个项目的文档。
边界：只管文档结构和可信度，不改业务代码；语义判断交给引用规范的人工核对，脚本只查机械问题。
形态：`SKILL.md`（规范 v1.5 正文，每次加载）+ `references/migration.md`（迁移步骤）+ `references/agents-rules.md`（AGENTS.md 片段）+ `scripts/check-docs.sh`（结构校验）。两份 references 只在迁移或补 AGENTS.md 规则时读取；每条规范只在一个文件里出现。

## 第三方来源

`superpowers`（`github.com/obra/superpowers`，锁定 v7.0.2，整包 15 个 skill）：构思、计划、TDD、调试、评审、分支收尾等开发流程。
边界：本仓库不修改其内容，只记版本；跨项目通用，不纳入自写清单维护。

## 计划中（尚无文件，不算承诺）

英语日记修正、简历项目编写、时间方向盘编写。做之前先写 spec 放 `changes/`。
