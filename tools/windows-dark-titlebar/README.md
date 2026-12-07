# Windows 深色标题栏（Oxygen 专用）

Oxygen 的主题 XML 只作用于 Swing 界面内部；Windows 原生标题栏由系统 DWM 渲染，
且 Java/Swing 应用不会主动声明深色标题栏（`DWMWA_USE_IMMERSIVE_DARK_MODE`），
所以即使 Windows 处于深色模式，Oxygen 窗口顶部也始终是白条。

本目录的小工具在系统层面对 Oxygen 的全部顶层窗口（主窗体 + Swing 对话框，
`SunAwtFrame` / `SunAwtDialog`）调用 `DwmSetWindowAttribute(20, 1)` 强制深色标题栏。
不注入 Oxygen 进程，深色值由 Windows 决定（约 #202020），无法精确跟随主题调色板。

## 文件

| 文件 | 作用 |
|---|---|
| `oxygen-dark-titlebar.ps1` | 监视循环：每 3 秒枚举 oxygen* 进程的带标题顶层窗口并重设深色属性（幂等，可抗 DWM/主题重置） |
| `register-task.ps1` | 注册隐藏计划任务 `OxygenDarkTitlebar`（登录自启）并立即启动。任务动作经 `conhost.exe --headless` 承载，**登录时不会弹出任何终端窗口** |
| `sample-titlebar.ps1` | 验证工具：PrintWindow 采样主窗口标题栏平均 RGB（深色 ≈ 32,32,32，浅色 ≈ 243,243,243） |

> 注：曾评估过编译为无控制台 exe 的方案，因不便开源而放弃；`conhost --headless`
> 包装的纯脚本方案达到同样的"无窗口"效果，且全部逻辑开源可审计。

## 安装

```powershell
pwsh tools\windows-dark-titlebar\register-task.ps1
```

## 卸载

```powershell
Unregister-ScheduledTask -TaskName OxygenDarkTitlebar -Confirm:$false
```

## 实现备注

- DWM 属性是合成器侧属性，可跨进程设置（无需管理员、无注入）。
- 窗口枚举放在 Add-Type 编译的 C# 辅助类里：PowerShell 脚本块转为 Win32 回调
  委托时会丢失闭包状态（本地变量在回调作用域内不可见），是首轮实现的失效根因。
- 每轮无条件重设而非"每个句柄只设一次"：DWM 主题重置或手动改回浅色后能自动恢复。
