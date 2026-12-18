---
name: huashu-design
description: 手动调用花叔设计，制作视觉原型、演示文稿、信息图、小红书图文或评审设计。
disable-model-invocation: true
---

# 花叔设计（手动入口）

仅在用户明确调用本技能时执行。命令后的文字就是本次设计需求；缺少需求时先询问。

用 `bash` 执行 `printf '%s\n' "${VENDORS_DIR:-$HOME/Documents/project/_vendors}/huashu-design"` 获取上游目录的绝对路径。先完整读取该目录的 `SKILL.md`，按其指南处理本次需求。上游的 `$HD`、脚本、素材和参考文档均以该目录为根，不以本入口或当前项目为根。交付文件写入用户指定的工作目录，不改上游副本。

如需调用外部生成服务、消耗付费额度或向第三方发送非公开素材，先说明用途并取得用户同意。
