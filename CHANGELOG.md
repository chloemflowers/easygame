# 更新日志与更名记录 (Changelog & Migration History)

## Unreleased

### Added
- NorGamer 作为第 19 个发布平台：可将 H5 游戏推到用户自己的 GitHub Pages，再调用 `https://norgamer.com/api/submit` 进入审核队列；正式送审仍需 `--confirm-submit`。


> **重要说明**：本项目自 **v2.2.0** 起正式更名为 **`easygame`**（仓库地址：`https://github.com/chloemflowers/easygame`，在线站：`https://chloemflowers.github.io/easygame/`）。
> **`easygame` 为当前唯一持续维护的最新版本**；原项目名 `ai-minigame-publisher`（v1.0.0 ～ v2.1.0）的所有历史 Release、提交记录均完整保留。
>
> **老用户无痛升级说明**：
> 1. 之前装在 `~/.agents/skills/ai-minigame-publisher` 的旧版依然可继续本地运行；
> 2. 重新运行新版（或旧链接自动跳转后的）`install.ps1` / `install.sh` 时，脚本会自动安装 `easygame` 并清理旧目录 `ai-minigame-publisher`，避免双份冲突；
> 3. 启动 `easygame` 本地工作台时，会自动检测并继承旧目录 `~/.ai-minigame-publisher/` 中已保存的大模型配置与平台 Key/Token 到 `~/.easygame/`，已填凭证不会丢失。

---

## v2.2.0 (`easygame`)
- **正式更名为 `easygame`**：统一 GitHub 仓库地址、在线站路径、Skill 标识名（`~/.agents/skills/easygame`）与 Release 安装包（`easygame-skill.zip`）。
- **无痛迁移机制**：安装脚本自动清理旧版 `ai-minigame-publisher` 目录；工作台自动继承 `~/.ai-minigame-publisher/` 中的本地凭证与 AI 配置至 `~/.easygame/`。
- **版本记录与更名提示**：新增 `CHANGELOG.md`，并在中英文 README 与在线站首页显著标注 `easygame` 为最新版本及历史变更脉络。

## v2.1.0 (原 `ai-minigame-publisher`)
- **小白可视化零门槛升级**：新增单平台扫码/网页授权轮询弹窗、可视化平台 Key/Token 本机凭证库（Roblox / itch.io / Meta / TapTap）、TapTap 开发者 ID 一键自动读取。
- **可视化 AI 配置独立大页**：内置 7 家主流大模型服务商卡片一键选 + 实测连通性按钮（`POST /api/llm/test`）。
- **双击启动器**：新增 Windows `start-studio.bat` 与 macOS `start-studio.command`，并支持在界面内切换任意本地小游戏文件夹。

## v2.0.0 (原 `ai-minigame-publisher`)
- **本地可视化工作台（`publish.mjs studio`）**：内置 36 个实测核验的 OpenGame 精选模板 + 动态拉取全部 400+ OpenGame 模板目录，按需只下载选中的单个游戏。
- **零模型改皮 + 可选大模型二创**：不配任何 API Key 即可改标题/简介/配色/封面（内置浏览器端 `cover.webp` → `cover.png` 无损转换与原版备份还原）；可选配任意 OpenAI 兼容接口一句话改游戏。
- **多选 / 预设 / 一键全选发布**：统一集成 17 个平台的勾选、全选、打包预览与二次确认正式提交。

## v1.3.0 (原 `ai-minigame-publisher`)
- **OpenGame 原生自动识别**：`inspect` 自动识别 `DESIGN.md`、`game.json`、`cover.webp`、`sdk.js`，自动推导标题简介并提示封面格式兼容。
- **平台矩阵从 13 扩展到 17 个**：新增 `itch-io`（官方 `butler` CLI + ZIP 回退）、`crazygames`、`wechat-minigame`、`telegram-miniapp`，新增 `opengame-combo` 与 `indie-web` 预设。

## v1.2.0 (原 `ai-minigame-publisher`)
- **在线交互站新增本地拖拽体检**：纯浏览器端本地分析小游戏目录并自动匹配兼容平台，上线内置示例小游戏试玩页（`/demo/`）。
- **自动 Release 流水线与增强编排**：新增 `login`、`status`、`scan`、`create-taptap-draft` 子命令与跨平台 CI 自动化测试。

## v1.0.0 ～ v1.1.0 (原 `ai-minigame-publisher`)
- 开源首个 13 平台零依赖 AI 小游戏多平台一键发布 Skill，支持官方 CLI 自动补装、二次确认提审门禁、离线 `launchpad.html` 一键发布台与双语文档。
