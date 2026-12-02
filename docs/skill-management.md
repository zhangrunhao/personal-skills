# 个人 Skill 管理指南

我在需要重复某个工作流程时才添加 skill。每次添加前，先确认它解决什么问题、文件来自哪里，以及靠什么工具完成实际操作。

## 安装与存放

| 来源 | 文件放在哪里 | 怎样管理 |
|---|---|---|
| 我自己写的 | 原稿放在本仓库的 `skills/<名称>/SKILL.md` | 用 Git 保留修改历史。决定启用时，在 `~/.agents/skills/` 下链接整个 skill 目录。 |
| 独立引入的第三方 skill | 可以和自写 skill 一样在本仓库保留一份，再链接到 `~/.agents/skills/` | 引入时记下上游链接和版本或提交号，连同附带的脚本一起检查，之后自己决定何时更新。 |
| 插件或 Codex 自带的 | 文件留在提供方管理的位置。本机常见的是 `~/.codex/plugins/cache/` 和 `~/.codex/skills/.system/` | 看清具体 skill 和提供它的插件，优先用客户端的启停开关。缓存目录可能随版本更换。 |

例如，将来写好 `skills/t5t-log/SKILL.md` 后，可在本仓库根目录运行下面两行。链接指向原稿，以后只改一份文件。

```sh
mkdir -p ~/.agents/skills
ln -s "$PWD/skills/t5t-log" ~/.agents/skills/t5t-log
```

只供某个项目使用时，可以把入口放在该项目的 `.agents/skills/`。换用其他客户端时，先确认它读取哪个目录，再决定是否链接同一份原稿。[Codex 的目录与符号链接说明](https://learn.chatgpt.com/docs/build-skills)

## 在 Codex 中启停和验证

1. 在**实际要工作的项目目录**启动 Codex CLI。如果这台 Mac 的终端提示 `codex: command not found`，可用下面的命令启动桌面版随附的程序。

   ```sh
   /Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex
   ```

2. 输入 `/skills`。选 **List skills** 查看 CLI 在这个项目发现的条目。要改开关，选 **Enable/Disable Skills**，用方向键移动、空格切换、`Esc` 退出。更改自动保存，再进同一页可核对状态。
3. 如果平时用桌面版，在**同一项目新开聊天**，输入 `$` 查看候选项。右侧的 `From …` 或 `Built-in` 表示来源。CLI 开关状态和桌面菜单分别核对。
4. 想知道某次聊天是否实际用过一项能力，展开那次任务的活动记录，查看读取了哪份说明、调用了哪个工具。例如，读取 Playwright 的 `SKILL.md` 只能确认读过说明；要确认打开过网页，还要看到浏览器操作记录。缺少记录时，把“最近一次使用”记为“未知”。

手工核对单项开关时，可查看 `~/.codex/config.toml` 中的 `[[skills.config]]`。Codex 支持用绝对路径匹配一份 `SKILL.md`，也支持按名称匹配所有同名项。[官方启停说明](https://learn.chatgpt.com/docs/build-skills#enable-or-disable-local-codex-skills)

## 我为什么保留一项能力

| 我想做的事 | 已经验证或选定的方式 |
|---|---|
| 读写 Word 和 PDF | 保留 **Documents** 和 **PDF**。普通文件读写用不到报告、预算或演示文稿模板。 |
| 操作浏览器 | 使用桌面版已有的浏览器工具。卸载独立的 Playwright skill 后，仍能看到浏览器工具。 |
| 读取 Notion | 已通过桌面控制，在登录的 Notion 应用里打开并读取过 `Projects`。 |
| 操作 GitHub | 使用已授权的 `gh`。等项目周报等操作形成固定步骤，再把步骤写成自己的 skill。 |

需要留一行清单时，我记录 **名称｜做什么｜谁提供｜实际文件位置｜在哪个客户端启用｜最近一次使用｜在哪里启停**。数量和启用状态以核对当天、实际使用的客户端为准。
