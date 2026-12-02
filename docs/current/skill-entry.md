# skill 入口与启用机制

最后验证：2026-12-02（在此日期核对过 `ls -l ~/.agents/skills`、`scripts/link.sh list`、Codex prompt-input 输出）

## 结论

只有一个入口目录：`~/.agents/skills`。Codex 和 Pi 都从这里读，仓库本身不是运行入口。
仓库里的原件是唯一改动点，升级或修改 skill 只改仓库，不动链接。

## 链接方式

| 类型 | 链接 | 指向 |
| --- | --- | --- |
| 自写 skill | `~/.agents/skills/<目录名>` | 本仓库 `skills/<目录名>` |
| 第三方 skill | `~/.agents/skills/<vendor>` | `~/Documents/project/_vendors/<vendor>/skills` |

自写 skill 扁平链接，一个 skill 一条；第三方整包链接一个文件夹，内部 skill 由 harness 递归发现。

## 启用操作

统一走 `scripts/link.sh`，不手工建链接：

```bash
./scripts/link.sh apply             # 建全部入口，幂等，可反复跑
./scripts/link.sh list              # 列出入口，标记失效链接
./scripts/link.sh remove <名称>      # 撤下某个入口，clone 与仓库原件保留
```

`apply` 同时完成：链接 `skills/` 下的自写 skill、按 `vendors.list` 克隆并锁定第三方版本、建第三方整包链接。落点可用 `SKILLS_DIR`、`VENDORS_DIR` 覆盖。

## 第三方版本管理

`vendors.list` 每行是 `名称|仓库|锁定版本`，当前只有 `superpowers|https://github.com/obra/superpowers.git|v7.0.2`。
第三方内容不提交进本仓库；升级只改清单版本号，再跑一次 `link.sh apply`。

## 已关闭的重复来源

`~/.codex/config.toml` 中 `[plugins."superpowers@openai-curated"]` 为 `enabled = false`。
Codex 插件市场缓存的是旧版本（5.1.3），与链接版本并存会让同名 skill 出现两套行为。关闭后 Codex 只读 `~/.agents/skills` 这一份。

## 适用 harness

Codex 和 Pi。不使用 Claude Code，不为它建任何入口。
Codex 需要支持 `~/.agents/skills` 的版本（本机 0.171.0-alpha.13.2 已验证）；Pi 递归扫描目录中的 `SKILL.md` 并跟随指向目录的符号链接。

## 验证

```bash
./scripts/link.sh list                                    # 入口齐全、无失效
ls -l ~/.agents/skills                                    # 链接指向正确
node -e "…"                                               # Pi 侧加载数量与重名检查
codex debug prompt-input "测试" | grep -o "superpowers:[a-z-]*"   # Codex 侧读到链接版本
```

## 已知约束

- 同一批 skill 不要同时通过多种路径可达，Pi 不按名称去重，会重复加载。
- 含中文提示的 shell 脚本必须用 `${var}` 展开，macOS 自带 bash 3.2 会把紧跟变量的多字节字符并入变量名。
