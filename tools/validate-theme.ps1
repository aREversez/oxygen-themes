#Requires -Version 7
<#
.SYNOPSIS
    Static validation for generated Oxygen themes: structural integrity vs the
    reference export, color value format, XML well-formedness.
.EXAMPLE
    pwsh tools/validate-theme.ps1 themes\rose-pine.xml
#>
param(
    [Parameter(Mandatory)]
    [string[]]$Paths,
    [string]$Reference = (Join-Path $PSScriptRoot '..\reference\light.xml')
)

$ErrorActionPreference = 'Stop'
[xml]$ref = Get-Content -LiteralPath $Reference -Raw
$refKeys = @{}
foreach ($e in $ref.serialized.serializableOrderedMap.SelectNodes('entry')) {
    $refKeys[$e.SelectSingleNode('String[1]').InnerText] = $true
}

$failed = $false
foreach ($path in $Paths) {
    $errors = [System.Collections.Generic.List[string]]::new()
    try { [xml]$doc = Get-Content -LiteralPath $path -Raw } catch { "$path`: NOT well-formed XML - $($_.Exception.Message)"; $failed = $true; continue }

    $entries = $doc.serialized.serializableOrderedMap.SelectNodes('entry')
    $keys = @{}
    foreach ($e in $entries) {
        $k = $e.SelectSingleNode('String[1]').InnerText
        if ($keys.ContainsKey($k)) { $errors.Add("duplicate key: $k") }
        $keys[$k] = $true
    }

    # key set must match the reference exactly
    $missing = $refKeys.Keys | Where-Object { -not $keys.ContainsKey($_) }
    $extra   = $keys.Keys     | Where-Object { -not $refKeys.ContainsKey($_) }
    if ($missing) { $errors.Add("missing keys: $($missing -join ', ')") }
    if ($extra)   { $errors.Add("extra keys: $($extra -join ', ')") }

    # color values must be R,G,B or R,G,B,A (spaces tolerated)
    $badColors = @()
    foreach ($e in $entries) {
        $v = $e.SelectSingleNode('String[2]')
        if ($v -and $v.InnerText -match '^\s*\d') {
            # values may be "R,G,B[,A]" or semicolon-separated lists of those
            $segments = $v.InnerText -split ';'
            $bad = $segments | Where-Object { $_ -match '\d' -and $_ -notmatch '^\s*\d{1,3}\s*(,\s*\d{1,3}\s*){2,3}$' }
            if ($bad) { $badColors += "$($e.SelectSingleNode('String[1]').InnerText)='$($v.InnerText)'" }
        }
    }
    if ($badColors) { $errors.Add("malformed color values: $($badColors -join '; ')") }

    if ($errors.Count) { $failed = $true; "FAIL $path"; $errors | ForEach-Object { "  - $_" } }
    else { "PASS $path ($($entries.Count) entries, key set matches reference)" }
}
if ($failed) { exit 1 }
