# Oxygen Author Theme

为 **Oxygen XML Editor** 定制的配色主题集：把主流编辑器主题的官方调色板移植到 Oxygen，
覆盖语法高亮（25 种文档类型）、编辑器/侧边栏/状态栏 UI、Author 可视化视图、校验与 Diff 等全部配色键。

支持 11 套主题、共 23 个变体：

| 主题 | 变体 | 模式 |
|---|---|---|
| Rosé Pine | `rose-pine`（main）/ `rose-pine-moon` / `rose-pine-dawn` | 暗 / 暗 / 亮 |
| Catppuccin | `catppuccin-mocha` / `catppuccin-macchiato` / `catppuccin-frappe` / `catppuccin-latte` | 暗 / 暗 / 暗 / 亮 |
| Everforest | `everforest`（dark）/ `everforest-light` | 暗 / 亮 |
| Gruvbox | `gruvbox`（dark）/ `gruvbox-light` | 暗 / 亮 |
| Nord | `nord` | 暗 |
| Panda | `panda` | 暗 |
| Atom One Dark | `atom-one-dark` | 暗 |
| Ayu | `ayu`（dark）/ `ayu-mirage` / `ayu-light` | 暗 / 暗 / 亮 |
| Flexoki | `flexoki`（dark）/ `flexoki-light` | 暗 / 亮 |
| Solarized | `solarized`（dark）/ `solarized-light` | 暗 / 亮 |
| Dracula | `dracula` / `dracula-soft` | 暗 / 暗 |

所有色值取自各主题官方调色板（Rose Pine palette、Catppuccin palette.json、sainnhe/everforest、
morhetz/gruvbox、nordtheme/nord、tinkertrain/panda-vscode、atom/one-dark-syntax、
ayu-theme/ayu-colors、kepano/flexoki、altercation/solarized、dracula/dracula-theme），
并按统一的语义角色映射到 Oxygen。来源明细见 [docs/porting-guide.md](docs/porting-guide.md)。

## 环境要求

- Oxygen XML Editor（Windows）
- PowerShell 7（`pwsh`，仅生成/校验主题时需要）

## 安装与启用

1. 把需要的主题 XML 复制到：

   ```
   %APPDATA%\com.oxygenxml\themes\
   ```

2. 在 Oxygen 中打开 **Options → Preferences → Appearance → Theme management**，选择对应主题
   （主题名 = XML 文件名去掉扩展名），按提示重启。

   也可以直接改 `%APPDATA%\com.oxygenxml\` 下作者选项文件中的 `lookAndFeel.theme` 值后重启
   （选项文件名随版本而异，需在 Oxygen 关闭状态下修改）。

> 暗色主题会自动启用 Oxygen 内置的暗色图标集（`ui.dark.theme=true`）。

## 目录结构

```
themes/                 生成产物：23 个可直接导入的 Oxygen 主题 XML
tools/
  palettes/             各主题官方调色板（15 个语义角色 × N 个变体）
  mappings/             Oxygen 主题键 → 语义角色 的映射（跨主题复用）
  port-theme.ps1        主题生成器
  validate-theme.ps1    静态校验器
author-css/             Author 模式"纸张"背景修复 CSS（见下文）
docs/porting-guide.md   完整移植流程、官方色值来源、映射表与经验记录
```

## 生成与校验

```powershell
# 由调色板 + 映射生成全部变体（输出到 themes/）
pwsh tools/port-theme.ps1 -Theme rose-pine

# 静态校验：XML 良构、键集与参考文件一致、色值格式合法
pwsh tools/validate-theme.ps1 -Paths (Get-ChildItem themes\*.xml | ForEach-Object FullName)
```

新增主题只需：

1. 新建 `tools/palettes/<theme>.json`（15 个角色 × N 个变体）
2. `pwsh tools/port-theme.ps1 -Theme <theme>`（预期零 WARN）
3. `pwsh tools/validate-theme.ps1`（预期全部 PASS）
4. 部署到 `%APPDATA%\com.oxygenxml\themes\` 并重启验证

细节见 [docs/porting-guide.md](docs/porting-guide.md)。

## Author 模式纸张背景修复

Oxygen 自带的 DITA 框架把 Author 页面硬编码为白色（`frameworks/dita/css/core/-page.css`），
主题键无法覆盖，导致亮色主题下出现突兀的白纸。

本仓库通过一层 CSS 让页面背景透明、继承当前主题的编辑器背景色，对全部 23 个主题自动生效：

1. 复制 `author-css/oxygen-theme-paper-auto.css` 到
   `frameworks/dita/oxygen-theme-paper-auto.css`
2. 在该目录的 `dita.framework` 中，把 `authorExtensionDescriptor → cssDescriptors →
   cssFile-array` 末尾追加一条指向该 CSS 的 `cssFile`（`alternate=false`、`title` 留空）
3. 重启 Oxygen

**注意：**

- 修改前请先备份 `dita.framework`（本机备份位于
  `%APPDATA%\com.oxygenxml\frameworks\backup\dita.framework.oxygen-theme-paper.bak`）。
- Oxygen 升级会覆盖 `dita.framework` 与新增 CSS，升级后需重新执行上述步骤。

## 已知注意事项

- 主题 XML 由脚本生成，请修改 `tools/` 下的调色板或映射后重新生成，不要直接手改 `themes/`。
- Oxygen 导出的参考文件中色值可能存在空格变体（如 `0,0, 255`），解析时按数字容错。
- `style.*` 键是字体样式位标志，不是颜色。
- 侧边栏/对话框使用 `surface`、编辑区使用 `base`，保留层次对比（v1.1 起的映射约定）。

## Windows 深色标题栏

Oxygen 主题管不到 Windows 原生标题栏（Java 应用不声明 `DWMWA_USE_IMMERSIVE_DARK_MODE`，
即使系统深色模式也是白条）。`tools/windows-dark-titlebar/` 提供一个小工具，
通过计划任务登录自启、每 3 秒对 Oxygen 全部窗口强制系统深色标题栏：

```powershell
pwsh tools\windows-dark-titlebar\register-task.ps1   # 注册并启动
```

详见 [tools/windows-dark-titlebar/README.md](tools/windows-dark-titlebar/README.md)。
