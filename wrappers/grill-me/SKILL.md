---
name: grill-me
description: 手动发起一轮或多轮方案追问，检查关键假设、取舍和边界。
disable-model-invocation: true
---

# 方案追问

仅在用户明确调用本入口时开始。命令后的内容是要讨论的方案；没有主题就先问主题。讨论本身不授权实施。

用 `bash` 执行 `printf '%s\n' "${VENDORS_DIR:-$HOME/Documents/project/_vendors}/mattpocock/skills/productivity/grilling/SKILL.md"`，再用 `read` 完整读取返回的文件，按其中的访谈方法分轮追问。上游的 `grill-me` 只是转发入口，这里直接读取 `grilling`，不要求用户再发第二条命令。文件缺失就说明需要从仓库运行 `./scripts/link.sh apply`，不要自行安装。

优先用已提供的材料或获准的只读工具核实事实，把需要取舍的问题留给用户。没有单独的委派授权时自行查证，不派子代理。用户确认理解一致或要求停止后结束本次访谈，不把追问模式延续到其他任务。
