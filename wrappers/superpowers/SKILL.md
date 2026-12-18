---
name: superpowers
description: 手动启动 Superpowers 开发流程，或只使用点名的调试、评审、验证等单项能力。
disable-model-invocation: true
---

# 按需使用 Superpowers

仅在用户通过 `/skill:superpowers` 启动后处理本次任务。命令后没写需求时，沿用当前明确的任务，目标不清才询问。只要求分析、设计或计划时，到指定阶段就停。用户说「轻量处理」时退出编排。项目规则禁止使用 Superpowers 时遵守项目规则。

## 读取方式

用 `bash` 执行 `printf '%s\n' "${VENDORS_DIR:-$HOME/Documents/project/_vendors}/superpowers/skills"` 获取上游目录。仅在进入某一步时用 `read` 读取该目录下对应的 `<技能名>/SKILL.md`。其中的相对路径按该文件所在目录解析，`superpowers:名称` 指向同一上游目录下的对应技能。不要预加载整包、启用全局自动调度或要求用户额外注册内部命令。缺少文件时指出缺失项，停止依赖它的操作，不自行安装或改为全量注册。

## 单项与流程

- **单项**：用户点名某一项，或参数以模块名开头时，只读指定模块并完成该步骤。即使上游引用其他流程，也不自动扩展。例如 `/skill:superpowers systematic-debugging 排查登录偶发失败` 不会转入设计、实施或分支收尾。
- **完整流程**：给出需求且未限定单项或阶段时，从第一个未完成的阶段开始。沿用已确认的需求、设计和计划，保留各阶段的确认条件，不重复已经确认的决策。

1. 用 `brainstorming` 讨论需求、约束和方案，确认设计。
2. 用 `writing-plans` 拆分实施步骤与验收标准。
3. 计划获准实施后默认用 `executing-plans`，按需读取 `using-git-worktrees`、`test-driven-development` 或 `systematic-debugging`。只有获得委派授权才用 `subagent-driven-development` 或 `dispatching-parallel-agents`。
4. 按需用 `requesting-code-review`、`receiving-code-review` 核对改动及反馈。未获委派授权时自行检查，不把自查称为独立评审。
5. 用 `verification-before-completion` 核验结果。仅当有独立开发分支需要收尾时，再读取 `finishing-a-development-branch`。

内部衔接不扩大操作权限。写回、委派、提交、合并、推送、清理分支及部署等仍需相应授权。验证未完成时说明原因，不报告为已通过。任务完成、取消或切换到无关任务后退出本流程。
