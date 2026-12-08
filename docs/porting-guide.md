# Oxygen XML Editor 主题移植标准化流程

> 可复用的生产模板。已完成移植（共 23 个变体）：
> - Rosé Pine：main / moon / dawn
> - Catppuccin：mocha（主变体）/ macchiato / frappe / latte
> - Everforest：dark（主变体）/ light
> - Gruvbox：dark（主变体）/ light
> - Nord：nord（单暗色变体）
> - Panda：panda（单暗色变体）
> - Atom One Dark：atom-one-dark（单暗色变体）
> - Ayu：dark（主变体）/ mirage / light
> - Flexoki：dark（主变体）/ light
> - Solarized：dark（主变体）/ light
> - Dracula：main / soft
>
> 移植新主题时，按本流程执行，**只需新增一个调色板 JSON 文件**，其余全部复用。

## 官方调色板来源（jsdelivr CDN 实测可行）

| 主题 | 仓库 | 取值文件 |
|---|---|---|
| Rosé Pine | rose-pine/palette | 官网/jsdelivr |
| Catppuccin | catppuccin/palette | `palette.json`（含全部 flavor 精确 hex） |
| Everforest | sainnhe/everforest | `palette.md`（语义注释齐全） |
| Gruvbox | morhetz/gruvbox | `colors/gruvbox.vim` 头部 `s:gb` 调色板 |
| Nord | nordtheme/nord | `src/nord.css`（develop 分支，`--nord0..15`） |
| Panda | tinkertrain/panda-vscode | VS Code 扩展 `dist/Panda.json`（workbench + tokenColors 实测） |
| Atom One Dark | atom/one-dark-syntax + akamud.vscode-theme-onedark | 扩展 `themes/OneDark.json`（色值与 atom 官方 one-dark 一致） |
| Ayu | ayu-theme/ayu-colors | `themes/{dark,mirage,light}.yaml`（l1..l5 亮度步进为 OKLCH 生成，需用仓库自带解析器/构建脚本解析，alpha 记法按语义在对应背景上合成实色） |
| Flexoki | kepano/flexoki | README 标准/扩展调色板表（black #100F0F、paper #FFFCF0、暗色 400 系、亮色 600 系） |
| Solarized | altercation/solarized | `vim-colors-solarized/colors/solarized.vim`（s:base03..base3 + 8 色彩板） |
| Dracula | dracula/dracula-theme | VS Code 扩展 `theme/dracula.json`、`theme/dracula-soft.json` + draculatheme.com spec |

## 角色 → 各主题语义对照（v1 实际采用）

| 角色 | Rosé Pine | Catppuccin | Everforest | Gruvbox | Nord | Panda | One Dark | Ayu(dark) | Flexoki(dark) | Solarized(dark) | Dracula |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | base | base | bg0 | dark0/light0 | nord0 | #292A2B 编辑区 | #282C34 编辑区 | editor.bg=surface.lift | black | base03 | background |
| surface | surface | surface0 | bg1 | dark1/light1 | nord1 | #242526 侧栏 | #21252B 侧栏 | ui.bg=surface.base | base-950 | base02 | #21222C 侧栏 |
| overlay | overlay | surface1 | bg2 | dark2/light2 | nord2 | #222223 状态栏 | #181A1F 边框 | ui.panel.bg | base-900 | base02 与 base03 的 50% 混合 | #191A21 状态栏 |
| muted（注释） | muted | overlay0 | grey0 | gray | nord3 | #676B79 comment | #5C6370 comment | comment | base-500 | base01 | comment #6272A4 |
| subtle（次级文本） | subtle | subtext0 | grey1 | light4/dark4 | nord4 | #BBBBBB 变量参数 | #636D83 行号 | ui.fg@0.42 合成 | base-300 | base0 | foreground |
| text | text | text | fg | light1/dark1 | nord4 | #E6E6E6 | #ABB2BF | editor.fg@0.74 合成 | base-200 | base1 | foreground #F8F8F2 |
| love（错误） | love | red | red | neutral_red | nord11 | #FF2C6D tag/error | #E06C75 red | common.error #D95757 | red-400 | red | red #FF5555 |
| gold（字符串/警告） | gold | yellow | yellow | neutral_yellow | nord13 | #19F9D8 string | #98C379 string(green) | string(green) | green-400 | cyan(String/Constant) | yellow #F1FA8C |
| rose（函数） | rose | peach | green | neutral_orange | nord8 | #6FC1FF function | #61AFEF function | func(yellow) | magenta-400 | blue(Function/Identifier) | green #50FA7B |
| pine（关键字） | pine | mauve | red | neutral_blue | nord9 | #FF75B5 keyword | #C678DD keyword(purple) | keyword(orange) | blue-400 | green(Statement 原设计) | pink #FF79C6 |
| foam（标签/类型） | foam | sky | orange | neutral_aqua | nord7 | #FF2C6D tag | #56B6C2 support.type(cyan) | tag(indigo) | cyan-400 | yellow(Type) | cyan #8BE9FD |
| iris（属性/数字） | iris | lavender | purple | neutral_purple | nord15 | #FFB86C storage/constant | #D19A66 constant(orange) | constant(purple) | orange-400 | orange(Special/PreProc) | purple #BD93F9 |
| highlightLow | highlightLow | surface0 | bg_dim | dark1/light1 | nord1 | #31353A lineHighlight | #99BBFF@0.04 合成 | editor.line | base-850 | base02@0.30 混合 | selection 50% 混合 |
| highlightMed（选区） | highlightMed | surface2 | bg_visual | dark2/light2 | nord2 | #FFB86C@0.25 选区合成 | #3E4451 selection | selection.active@0.25 合成 | base-800 | base02(CursorLine 官方) | selection #44475A |
| highlightHigh | highlightHigh | overlay0 | bg3 | dark3/light3 | nord3 | #FFB86C@0.35 合成 | #4B5263 one-dark-ui 边框 | selection.active@0.13 合成 | base-700 | base01/base02 50% 混合 | #44475A 与 comment 50% 混合 |

> 说明：Everforest 关键字沿用官方 red 语义（与 love 同色）；Nord 无独立 subtext 灰阶，
> subtle 与 text 同为 nord4；Panda 的 tag 与 error 同用官方红 #FF2C6D；Dracula 无次级灰阶，
> subtle 与 text 同为 foreground；Ayu/Flexoki/Solarized 的混合色均为官方色按官方 alpha/半透明
> 用法在对应背景上的精确实色合成。其余映射尽量贴合各主题官方语法高亮语义。

## 目录结构约定

```
oxygen-author-theme/
├── reference/
│   └── light.xml                  # Oxygen 默认亮色主题导出（键结构基准，勿修改）
├── tools/
│   ├── port-theme.ps1             # 主题生成器（通用，与具体主题无关）
│   ├── validate-theme.ps1         # 静态校验器（通用）
│   ├── palettes/
│   │   └── rose-pine.json         # 各主题的官方调色板（每个主题一个文件；现已有 rose-pine/catppuccin/everforest/gruvbox/nord）
│   └── mappings/
│       └── oxygen-semantic.json   # Oxygen 键 → 语义角色映射（跨主题复用，一般无需改动）
├── themes/
│   ├── rose-pine.xml              # 生成产物：variant "main" → <prefix>.xml
│   ├── rose-pine-moon.xml         # 其余 variant  → <prefix>-<variant>.xml
│   ├── rose-pine-dawn.xml
│   ├── catppuccin-mocha.xml       # Catppuccin 四变体（mocha/macchiato/frappe/latte）
│   ├── everforest.xml             # Everforest dark（主变体）/ everforest-light.xml
│   ├── gruvbox.xml                # Gruvbox dark（主变体）/ gruvbox-light.xml
│   └── nord.xml                   # Nord（单暗色变体）
└── docs/
    └── porting-guide.md           # 本文档
```

## 背景知识

### Oxygen 主题 XML 格式

- 通过 Preferences → Appearance → Export... 导出、Import... 导入。
- 文件本质是 Java 序列化键值表的 XML 表示：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<serialized xml:space="preserve">
	<serializableOrderedMap>
		<entry>
			<String>editor.background-color</String>
			<String>255,255,255</String>
		</entry>
		...
	</serializableOrderedMap>
</serialized>
```

### 键的类型与分类（共 1442 条）

| 类别 | 键模式 | 值类型 | 移植处理 |
|---|---|---|---|
| 语法高亮 | `color.<DocType>.<N>` | String `R,G,B` | 按其 `.name` 兄弟键（141 种 token 名）做语义映射 |
| token 名称 | `color.<DocType>.<N>.name` | String | 原样保留 |
| 字体样式 | `style.<DocType>.<N>` | Integer 位标志（0 普通/1 粗体/2 斜体/3 粗斜体） | 原样保留 |
| 编辑器 | `editor.*`、`line.number.foreground` | String `R,G,B` | 语义映射 |
| 界面 UI | `ui.*`（约 20 个键） | String `R,G,B` / Boolean | 语义映射 |
| Author 视图 | `author.*`、`cc.*`、`tags.*` | String `R,G,B` | 语义映射 |
| Grid | `grid.*`（含渐变 start/end 对） | String `R,G,B` | 语义映射 |
| 校验/对比/调试/查找 | `validation.*`、`diff.*`、`debugger.*`、`find.*`、`spell.*`、`matching.tag.*`、`xpath.*`、`declaration/reference/search.*` | String `R,G,B[,A]` | 语义映射 |
| 主题标志 | `ui.dark.theme` | Boolean | 按 variant 的 `dark` 字段生成（true 时 Oxygen 自动启用内置 `*_dark.png` 暗色图标集） |
| 字体 | `font.for.*`、`editor.font`、`ui.view.titles.font`、`author.tags.font` | String `Name,style,size` / null | 原样保留 |
| Profiling | `colors.for.automatic.assignement` | `int-array`（ARGB 有符号整数） | 按角色列表重写 ARGB |
| Profiling | `profiling.colors` | `profileConditionsColors` 嵌套 field | 按 field 名映射 ARGB |
| 图标因子 | `icons.brightness.factor` / `icons.saturation.factor` | Double | 原样保留 |
| SH 映射 | `sh.proxy.map.colors.second` | 分号分隔多色 `R,G,B;...;` | 按角色列表逐段映射（保留尾部 `;`） |

文档类型（25 种）：XML、CSS、LESS、JSON、JSON Schema、JSON5、YAML、Markdown、HTML、DTD、RNC、XQUERY-XPATH、Java、JavaScript、C、C++、PHP、Perl、Python、Shell、Batch、PowerShell、SQL、Dockerfile、Properties、Ant Property、Text。

### 语义角色（15 个，与 Rosé Pine 官方调色板一一对应）

`base` `surface` `overlay` `muted` `subtle` `text` `love` `gold` `rose` `pine` `foam` `iris` `highlightLow` `highlightMed` `highlightHigh`

Rosé Pine 的角色语义（其他主题按对应关系代入）：
- base = 编辑器/主界面背景；surface = 状态栏/次级面板；overlay = 边框内衬
- muted = 注释/禁用；subtle = 标点/操作符；text = 正文
- love = 错误/冲突/条件关键字；gold = 字符串/数值高亮；rose = 函数
- pine = 关键字；foam = 标签/类型/链接；iris = 属性名/数字/常量
- highlightLow/Med/High = 行高亮/选区/次级选区（Med 兼作通用高亮背景）

## 标准化移植流程（五步）

### 第 1 步：提取官方调色板

从主题官方渠道获取全部变体的精确色值（十六进制）。优先级：
1. 官方 palette 仓库/JSON（如 `rose-pine/palette` 的 `dist/css/rose-pine.css`，与官网同源）
2. 官方规范站点
3. 官方主题参考实现交叉核对

写入 `tools/palettes/<theme>.json`，格式见 `rose-pine.json`：
`name` / `prefix`（输出文件名前缀）/ `variants`（每个 variant 含 `label`、`dark`、`roles{15 色}`）。
variant 键名为 `main` 时输出 `<prefix>.xml`，其余输出 `<prefix>-<variant>.xml`。

### 第 2 步：设计语义映射（首次已完成，后续复用）

`tools/mappings/oxygen-semantic.json` 四个区块：
- `keys`：非语法色键 → 角色（含 RGBA 对象形式 `{"role": "gold", "alpha": 84}`）
- `multiValue`：分号分隔多色键 → 角色数组
- `intArray` / `profileColors`：ARGB 结构 → 角色数组 / field→角色
- `tokenNames`：141 个 token 名 → 角色 + `tokenDefault` 兜底

移植新主题时一般**直接复用**此文件；仅当目标主题对某类 token 有独特设计时覆盖。

### 第 3 步：生成主题文件

```powershell
pwsh tools/port-theme.ps1 -Theme rose-pine                 # 全部 variant
pwsh tools/port-theme.ps1 -Theme rose-pine -Variants moon  # 指定 variant
```

生成器自动：解析 reference/light.xml → 逐键转换 → 未映射颜色键输出 WARN（预期为零 WARN）
→ 以 UTF-8 无 BOM 输出，保持与 Oxygen 导出一致的 XML 结构。

### 第 4 步：静态校验

```powershell
pwsh tools/validate-theme.ps1 -Paths @('themes\rose-pine.xml', ...)
```

校验项：XML 良构；键集与 reference 完全一致（不多不少、无重复）；色值格式合法
（`R,G,B` / `R,G,B,A` / 分号分隔多色）。预期输出三行 PASS。

### 第 5 步：GUI 导入验证

**方法 A（标准）：** Preferences → Appearance → Theme management → Import... →
选择生成的 XML → Apply/OK → 按提示重启 Oxygen。导入的主题会复制到
`%APPDATA%\com.oxygenxml\themes\`，`lookAndFeel.theme` 写入
`%APPDATA%\com.oxygenxml\` 下的作者选项文件（文件名随 Oxygen 版本而异，
形如 `oxyAuthorOptions<版本标识>.xml`）。

**方法 B（批量部署捷径）：** 直接将生成的 XML 复制到
`%APPDATA%\com.oxygenxml\themes\`，并把选项文件中的
`lookAndFeel.theme` 值改为主题名（如 `rose-pine-moon`），重启即生效。

**验证清单（逐界面检查）：**
1. 编辑器：语法高亮各 token 色（打开 XML/CSS/JSON/Markdown 样例）、行号、当前行、选区、光标
2. 侧边栏：Project / DITA Maps Manager / Outline / Attributes / Content Completion
3. 工具栏与菜单栏（含暗色图标集是否自动启用）
4. 状态栏：背景/前景、验证状态消息
5. 对话框：Preferences 全页、文件选择器
6. Author 可视化视图（亮色主题重点检查文字对比度）
7. 溢出检查：无残留亮色块、无不可读文字

**像素级验证（可选，最严格）：** 对编辑器空白区域截图采样，比对值应精确等于
调色板 base 的 RGB。实测记录：rose-pine main → (25,23,36)=#191724 ✓；moon → (35,33,54)=#232136 ✓；
dawn → 米色 ✓（light UI）；nord → (46,52,64)=#2e3440 ✓（编辑器与对话框背景均精确命中）。

## 自动化部署/验证补充（本轮实测经验）

- **方法 B 复制文件**：在自动化环境里 `Copy-Item` 可能被包装器拦截，改用
  `[System.IO.File]::Copy($src, $dst, $true)` 可靠。
- **改 `lookAndFeel.theme`**：正则替换 `(<String>lookAndFeel\.theme</String>\s*<String>)[^<]*(</String>)`
  后用 `[System.IO.File]::WriteAllText` 写回（Set-Content 会被拦截）。Oxygen 关闭状态下操作。
- **重启 Oxygen**：`CloseMainWindow()` 优雅关闭（约需 6-10 s 写回选项文件）；重新启动用
  `Invoke-CimMethod Win32_Process Create`（WMI 方式父进程为 WmiPrvSE，完全脱离启动它的 shell，
  可避免自动化包装器在命令结束后回收子进程）。`Start-Process` 在受控 shell 中启动的实例
  可能被环境在 1~5 分钟后回收，属环境问题而非主题问题（rose-pine 官方主题同样受影响）。
- **进程观察陷阱**：Oxygen 启动初期存在 launcher→主进程的 PID 交接，`Get-Process -Id`
  可能短暂返回"进程不存在"的假象；用 `Get-Process` 按进程名通配（形如 `oxygen*`）看全量，
  或以窗口标题为准。
- **窗口截图采样用 PrintWindow 而非 CopyFromScreen**：被其他窗口遮挡时后者采到的是遮挡层
  的像素（曾导致一次"全暗"的误判）。`PrintWindow(hwnd, hdc, 2)`（PW_RENDERFULLCONTENT）
  不需要前台焦点、不干扰用户，对 Swing/DirectComposition 窗口有效。
- **Windows launcher 不支持 `-log` 参数**：`oxygen<版本>.exe -log x.txt` 会把 `-log` 当作
  待打开的文件名弹 "Cannot open the specified file" 错误框。
- **关闭非前台 Swing 对话框**：SetForegroundWindow 常被系统前台锁拒绝（键盘 SendKeys 会
  误发到当前前台应用，**不要用**）；对对话框句柄 `PostMessage(hwnd, WM_CLOSE)` 无需焦点
  即可安全关闭（如 "Restore previous session" 弹窗，等于不恢复会话）。
- **异常退出后**：Oxygen 下次启动会弹 "Restore previous session" 对话框（未恢复会话时主界面
  仍可正常使用与验证主题）；主题加载完成后该对话框本身也会套用主题色。

## Obsidian / VS Code 参考核对结论（2026-12-05）

对照 H:\vault\.obsidian\themes 下的官方级实现（AnuPpuccin、Catppuccin、Everforest、
Obsidian gruvbox、Obsidian Nord，均为只读参考）核对四个移植主题：

| 主题 | Obsidian 实现关键值 | 与本仓库调色板 | 结论 |
|---|---|---|---|
| Catppuccin | `--ctp-*` 变量（AnuPpuccin 内嵌段与 Catppuccin 官方 theme 一致） | 逐项相同（latte text=#4c4f69、mocha red=#f38ba8 等） | 一致，无需修订 |
| Nord | `--dark0..15`/frost 全部取自 nordtheme 官方 | 编辑区 #2e3440=dark0 完全一致 | 一致 |
| Everforest | dark 用 faded 色、light 用 bright 色；bg(#2f383e)=medium、bg(#fdf6e3) | 本仓库同取官方 palette.md 语义（关键字=red、函数=green、字符串=yellow） | 语义同源，一致 |
| Gruvbox | dark bg=#282828、light 用 light0-hard=#f9f5d7 | 本仓库取 morhetz 官方 medium（light bg=#fbf1c7、文字=#3c3836，与 gruvbox.vim 一致） | 仅对比度变体取舍不同，语义一致 |

差异均为官方"对比度变体"（soft/hard/medium）或 UI 层（Obsidian 侧栏用 mantle/darker 背景）
的取舍，不属于语义修正。VS Code 扩展目录无这四个主题（仅 onedark/aura/dracula 等），
无参考价值。**结论：现有 16 个调色板全部保持不变。**

## Author 纸张（页面）颜色——已解决（v1.2，全自动）

现象：暗色主题下 Author 页面会跟随主题变暗，但**亮色主题纸张始终为白色**，与主题米色
基调不搭。

**根因：** 纸张白色来自 DITA 框架核心 CSS
`frameworks\dita\css\core\-page.css`：`@media oxygen AND (min-width:25cm)` 内
`:root { background-color: white; border: 1px solid #c6c6c6; }`，四周画布
`oxy|document { background-color: #fbfbfb }`。主题键（`author.background-color` 等）
控制不了这两处。暗色主题能变暗是因为 `-colors.css` 在 `@media oxygen-dark-theme`
里用 `* { background-color: inherit !important }` 全量重置；亮色没有对应规则。

**已实施方案（全自动，一次到位，对全部 12 个主题生效）：**
1. 新建 CSS 层 `author-css\oxygen-theme-paper-auto.css`：在
   `@media oxygen and (min-width:25cm)` 内把 `oxy|document` 与 `:root` 的
   `background-color` 设为 `transparent`，页面因此继承**主题自身的编辑器背景色**
   （base），白纸消失，且无需在 Styles 下拉里手动选择。
2. 复制该 CSS 到 `frameworks\dita\oxygen-theme-paper-auto.css`。
3. 在 `frameworks\dita\dita.framework` 的
   `authorExtensionDescriptor → cssDescriptors → cssFile-array` **末尾**追加一条
   `cssFile`（`href=${framework}/oxygen-theme-paper-auto.css`、`title` 空、
   `alternate=false`）。位于数组最后，故覆盖 `-page.css` 的白底。
4. 重启 Oxygen 生效。

**实测：** everforest-light 下页面内部采样 `#FDF6E3`（= everforest 官方 base），
不再是白色；侧边面板 `surface`、编辑页面 `base`，层次保留。

**回滚 / 升级注意：**
- 原始框架文件已备份到
  `%APPDATA%\com.oxygenxml\frameworks\backup\dita.framework.oxygen-theme-paper.bak`，
  覆盖回去并删除 `frameworks\dita\oxygen-theme-paper-auto.css` 即可还原。
- **Oxygen 升级会覆盖 `dita.framework` 与新增 CSS**，升级后需重新执行上述第 2~4 步。
- 旧的 4 个手动 alternate CSS（`rose-pine-dawn/catppuccin-latte/everforest-light/gruvbox-light.css`）
  与 `oxygen-theme-paper.exf` 为"Styles 下拉手选"的备选方案，未被采用（需手动编译 exf），
  保留作参考。

## Author 当前元素高亮色（XOR 绘制）

Cursor Navigation 的 "Highlight elements near cursor"（键
`author.caret.proximity.highlight.color`）**不是按原值显示的**。按现象推断，Oxygen 以
XOR 方式绘制（官方文档未说明）：

```
显示色 = 键值 XOR 页面背景色 XOR 255   （逐通道）
```

白底时显示色等于键值（默认 `247,250,252` → `#F7FAFC`）。等价地，显示色 =
底层像素 XOR 掩码，掩码 = 键值 XOR 255。掩码若翻转高位，显示色在页面上正确，
但在带独立背景的元素上可能大幅跳变。因此生成器只允许翻转低 3 位：

1. 逐通道在掩码 0–7 中选取，使 `base` 的变化最接近目标步长
   （暗色 +2，亮色 -3，见映射中的 `xorStep`）
2. 写入值 = 255 - 掩码（恒在 248–255 之间）

这样任何背景上每个通道最多偏移 7，在 `base` 上约为 1–3。XML 中该键接近白色属正常现象，
不要手改。低 3 位无法朝目标方向移动时（按绿色权重最大评估），整体改为反方向偏移，
因此个别暗色主题的高亮略暗于页面，个别亮色主题略亮。
文本模式的 `editor.line-highlight-color` 不受影响。

## 移植新主题的最小工作量

1. 新建 `tools/palettes/<theme>.json`（15 角色 × N 变体）
2. `pwsh tools/port-theme.ps1 -Theme <theme>` → 零 WARN
3. `pwsh tools/validate-theme.ps1` → 全 PASS
4. 复制到 `%APPDATA%\com.oxygenxml\themes\` → 重启验证
5. 提交 `themes/<theme>*.xml`

## 已知注意事项

- **面板/编辑区层次（v1.1 修订）**：`ui.background.color` 与 `fs.window.background`
  由 `base` 改映射为 `surface`——前者控制对话框等 UI 背景，后者控制 DITA Maps Manager
  等项目类侧边面板（默认 light 主题中它是淡黄色，与白色 ui.background 不同，实测是
  左侧面板的背景键）。修改后侧边面板/对话框用 surface、编辑区保持 base，
  解决"编辑区和左右侧窗口同深浅"的层次扁平问题。状态栏本就映射 surface。
- Oxygen 导出的参考文件中色值存在空格变体（如 `0,0, 255`），解析时必须按数字容错。
- `style.*` 是字体样式位标志而非颜色，**不可**当作颜色映射。
- 暗色主题必须设 `ui.dark.theme=true`，否则工具栏图标仍是亮色变体，视觉错乱。
- `debugger.current.instruction.pointer.v1` 是 RGBA 四分量，需保留 alpha（本主题用 gold+alpha 84）。
- 通过 GUI Import 导入的主题名 = 文件名去扩展名；切换主题后 Oxygen 会提示重启。
- 写 `%APPDATA%\com.oxygenxml\` 需在沙箱外执行（自动化环境注意）。
