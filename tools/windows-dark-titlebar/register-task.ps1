#Requires -Version 7
<#
.SYNOPSIS
    Registers a hidden scheduled task that runs oxygen-dark-titlebar.ps1
    at logon. Run once from an elevated or normal prompt:

        pwsh -File register-task.ps1

    The task action is wrapped in "conhost.exe --headless" so the console
    host creates a HIDDEN window - no terminal pops up at logon (pwsh
    alone would visibly open a Windows Terminal window every boot).

    To remove:  Unregister-ScheduledTask -TaskName OxygenDarkTitlebar -Confirm:$false
#>

$scriptPath = Join-Path $PSScriptRoot 'oxygen-dark-titlebar.ps1'

$action   = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\conhost.exe" `
            -Argument "--headless pwsh -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
# domain-qualified: a bare user name of an AD account may not resolve to a SID
$trigger  = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -StartWhenAvailable -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName 'OxygenDarkTitlebar' -Action $action -Trigger $trigger `
    -Settings $settings -Description 'Force dark native title bars on Oxygen XML Editor windows' `
    -Force -ErrorAction Stop | Out-Null

"registered task 'OxygenDarkTitlebar' (runs hidden at logon)"
Start-ScheduledTask -TaskName 'OxygenDarkTitlebar' -ErrorAction Stop
"started; check with:  Get-ScheduledTask OxygenDarkTitlebar"
