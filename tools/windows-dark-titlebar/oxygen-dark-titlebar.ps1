#Requires -Version 7
<#
.SYNOPSIS
    Forces Windows dark native title bars on all Oxygen XML Editor windows
    (main frame + Swing dialogs), which Java apps do not request themselves.

.DESCRIPTION
    Polls every few seconds for visible top-level windows belonging to
    Oxygen processes and calls DwmSetWindowAttribute(DWMWA_USE_IMMERSIVE_DARK_MODE)
    on each. DWM attributes are compositor-side properties, so this works
    cross-process without injecting anything into Oxygen.

    Window enumeration is done inside a compiled C# helper (PowerShell
    scriptblock delegates lose closure state when marshalled as callbacks).

    Intended to run hidden at logon via a scheduled task
    (see register-task.ps1).

.EXAMPLE
    pwsh -NoProfile -File oxygen-dark-titlebar.ps1   # run in foreground
#>

$ErrorActionPreference = 'SilentlyContinue'

if (-not ('DarkTitle.Helper' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

namespace DarkTitle
{
    public static class Helper
    {
        private delegate bool EnumProc(IntPtr h, IntPtr lp);

        [DllImport("user32.dll")] private static extern bool EnumWindows(EnumProc cb, IntPtr lp);
        [DllImport("user32.dll")] private static extern bool IsWindowVisible(IntPtr h);
        [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
        [DllImport("user32.dll")] private static extern IntPtr GetAncestor(IntPtr h, uint flags);
        [DllImport("user32.dll")] private static extern int GetWindowLong(IntPtr h, int index);
        [DllImport("dwmapi.dll")] private static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int val, int size);

        private const int GWL_STYLE = -16;
        private const int WS_CAPTION = 0x00C00000;
        private const uint GA_ROOT = 2;
        private const int DWMWA_USE_IMMERSIVE_DARK_MODE_OLD = 19;
        private const int DWMWA_USE_IMMERSIVE_DARK_MODE = 20;

        public static List<IntPtr> TopLevelWithCaption(HashSet<uint> pids)
        {
            var result = new List<IntPtr>();
            EnumWindows((h, lp) =>
            {
                if (!IsWindowVisible(h)) return true;
                uint pid; GetWindowThreadProcessId(h, out pid);
                if (!pids.Contains(pid)) return true;
                if (GetAncestor(h, GA_ROOT) != h) return true;      // top-level only
                if ((GetWindowLong(h, GWL_STYLE) & WS_CAPTION) != WS_CAPTION) return true;
                result.Add(h);
                return true;
            }, IntPtr.Zero);
            return result;
        }

        public static int SetDark(IntPtr h)
        {
            int v = 1;
            int hr = DwmSetWindowAttribute(h, DWMWA_USE_IMMERSIVE_DARK_MODE, ref v, 4);
            if (hr != 0) hr = DwmSetWindowAttribute(h, DWMWA_USE_IMMERSIVE_DARK_MODE_OLD, ref v, 4);
            return hr;
        }
    }
}
'@
}

# re-apply every round (cheap syscall, also survives DWM/theme resets)
while ($true) {
    $ids = @(Get-Process | Where-Object { $_.ProcessName -like 'oxygen*' } | ForEach-Object { [uint32]$_.Id })
    if ($ids.Count -gt 0) {
        $pids = [System.Collections.Generic.HashSet[uint32]]::new([uint32[]]$ids)
        foreach ($h in [DarkTitle.Helper]::TopLevelWithCaption($pids)) {
            [void][DarkTitle.Helper]::SetDark($h)
        }
    }
    Start-Sleep -Seconds 3
}
