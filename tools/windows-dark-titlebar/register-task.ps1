#Requires -Version 7
<#
.SYNOPSIS
    Registers a hidden scheduled task that runs oxygen-dark-titlebar.ps1
    at logon. Run once from an elevated or normal prompt:

        pwsh -File register-task.ps1

    To remove:  Unregister-ScheduledTask -TaskName OxygenDarkTitlebar -Confirm:$false
#>

$scriptPath = Join-Path $PSScriptRoot 'oxygen-dark-titlebar.ps1'
$pwsh = (Get-Command pwsh).Source

$action   = New-ScheduledTaskAction -Execute $pwsh `
            -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$scriptPath`""
$trigger  = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -StartWhenAvailable -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName 'OxygenDarkTitlebar' -Action $action -Trigger $trigger `
    -Settings $settings -Description 'Force dark native title bars on Oxygen XML Editor windows' `
    -Force | Out-Null

"registered task 'OxygenDarkTitlebar' (runs hidden at logon)"
Start-ScheduledTask -TaskName 'OxygenDarkTitlebar'
"started; check with:  Get-ScheduledTask OxygenDarkTitlebar"
