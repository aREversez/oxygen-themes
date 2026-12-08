#Requires -Version 7
<#
.SYNOPSIS
    Portable Oxygen XML Editor theme generator.
    Transforms the default light theme export (reference/light.xml) into a new
    color theme by applying a semantic role mapping against a palette JSON.

.DESCRIPTION
    Reusable production template for porting color themes (Rosé Pine, Catppuccin,
    Everforest, Gruvbox, Nord, ...) to Oxygen XML Editor / Author.

    Inputs:
      - tools/palettes/<theme>.json        official palette values, one or more variants
      - tools/mappings/oxygen-semantic.json  Oxygen key / token-name -> palette role mapping
      - reference/light.xml                Oxygen default light theme export (key structure reference)

    Outputs:
      - themes/<prefix>.xml                (variant "main")
      - themes/<prefix>-<variant>.xml      (all other variants)

.EXAMPLE
    pwsh tools/port-theme.ps1 -Theme rose-pine
    pwsh tools/port-theme.ps1 -Theme rose-pine -Variants moon,dawn
#>
param(
    [Parameter(Mandatory)]
    [string]$Theme,

    [string]$Reference = (Join-Path $PSScriptRoot '..\reference\light.xml'),
    [string]$Mapping   = (Join-Path $PSScriptRoot 'mappings\oxygen-semantic.json'),
    [string]$OutDir    = (Join-Path $PSScriptRoot '..\themes'),
    [string[]]$Variants
)

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
function Convert-HexToRgb {
    param([string]$Hex)
    $h = $Hex.TrimStart('#')
    return @{ R = [Convert]::ToInt32($h.Substring(0, 2), 16)
              G = [Convert]::ToInt32($h.Substring(2, 2), 16)
              B = [Convert]::ToInt32($h.Substring(4, 2), 16) }
}

function Convert-RgbToArgbInt {
    # opaque ARGB encoded as signed int32 (Oxygen stores colors this way)
    param([int]$R, [int]$G, [int]$B)
    $v = [long]0xFF000000 -bor ([long]$R -shl 16) -bor ([long]$G -shl 8) -bor [long]$B
    if ($v -gt [int]::MaxValue) { $v -= 4294967296 }
    return [int]$v
}

function Test-ColorString {
    # "R,G,B" or "R,G,B,A" (spaces tolerated, as found in Oxygen exports)
    param([string]$Value)
    return $Value -match '^\s*\d{1,3}\s*,\s*\d{1,3}\s*,\s*\d{1,3}\s*(,\s*\d{1,3}\s*)?$'
}

function Convert-ColorString {
    param([string]$Value, [hashtable]$Role)
    $parts = @(($Value -split ',') | ForEach-Object { [int]$_.Trim() })
    $rgb = Convert-HexToRgb $Role.Hex
    if ($parts.Count -ge 4 -or $Role.ContainsKey('Alpha')) {
        $a = if ($Role.ContainsKey('Alpha')) { $Role.Alpha } else { $parts[3] }
        return ("{0},{1},{2},{3}" -f $rgb.R, $rgb.G, $rgb.B, $a)
    }
    return ("{0},{1},{2}" -f $rgb.R, $rgb.G, $rgb.B)
}

function Convert-ToXorStep {
    # Oxygen XOR-paints this highlight: shown = pixel ^ (stored ^ 255), per channel.
    # Only the low 3 bits may flip, so the shown color stays within 7 levels of
    # whatever is underneath, including elements with their own background.
    # Per channel, pick the flip that moves $Background closest to $Step levels.
    # If the low bits fit the opposite direction better (green weighs most, as in
    # perceived lightness), the whole color goes that way instead.
    param([string]$Background, [int]$Step)
    $bg = Convert-HexToRgb $Background
    $weight = @{ R = 2; G = 7; B = 1 }
    $bestScore = [int]::MaxValue
    foreach ($target in $Step, (-$Step)) {
        $score = 0
        $stored = foreach ($c in 'R', 'G', 'B') {
            $best = 0
            $bestMiss = [Math]::Abs($target)
            foreach ($mask in 1..7) {
                $miss = [Math]::Abs(($bg[$c] -bxor $mask) - $bg[$c] - $target)
                if ($miss -lt $bestMiss) { $best = $mask; $bestMiss = $miss }
            }
            $score += $weight[$c] * $bestMiss
            255 - $best
        }
        if ($score -lt $bestScore) { $bestScore = $score; $result = $stored -join ',' }
    }
    return $result
}

function Resolve-Role {
    # normalize a mapping entry (plain string role OR object {role, alpha}) into @{Hex, Alpha}
    param($MappingEntry, [hashtable]$Roles)
    $roleName  = if ($MappingEntry -is [string]) { $MappingEntry } else { $MappingEntry.role }
    $alpha     = if ($MappingEntry -isnot [string] -and $MappingEntry.alpha) { $MappingEntry.alpha } else { $null }
    if (-not $Roles.ContainsKey($roleName)) { throw "Unknown palette role '$roleName' (add it to the palette JSON)" }
    $hex = $Roles[$roleName]
    $r = @{ Hex = $hex }
    if ($alpha) { $r.Alpha = [int]$alpha }
    return $r
}

# ---------------------------------------------------------------------------
# Load inputs
# ---------------------------------------------------------------------------
$palettePath = Join-Path $PSScriptRoot "palettes\$Theme.json"
if (-not (Test-Path $palettePath)) { throw "Palette not found: $palettePath" }
if (-not (Test-Path $Reference))   { throw "Reference theme not found: $Reference" }

$palette = Get-Content $palettePath -Raw | ConvertFrom-Json -AsHashtable
$map = Get-Content $Mapping -Raw | ConvertFrom-Json -AsHashtable
[xml]$src = Get-Content -LiteralPath $Reference -Raw

if (-not $Variants -or $Variants.Count -eq 0) { $Variants = @($palette.variants.Keys) }

New-Item $OutDir -ItemType Directory -Force | Out-Null

foreach ($variantName in $Variants) {
    if (-not $palette.variants.ContainsKey($variantName)) { throw "Variant '$variantName' not in $Theme.json" }
    $variant = $palette.variants[$variantName]
    $roles = $variant.roles
    $isDark = [bool]$variant.dark

    $outFileName = if ($variantName -eq 'main') { "$($palette.prefix).xml" } else { "$($palette.prefix)-$variantName.xml" }
    $outPath = Join-Path $OutDir $outFileName

    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
    [void]$sb.AppendLine('<serialized xml:space="preserve">')
    [void]$sb.AppendLine("`t<serializableOrderedMap>")

    $warn = [System.Collections.Generic.List[string]]::new()
    $entryCount = 0

    # pre-index all keys -> value node (token .name lookup must be O(1))
    $keyIndex = @{}
    foreach ($e2 in $src.serialized.serializableOrderedMap.SelectNodes('entry')) {
        $keyIndex[$e2.SelectSingleNode('String[1]').InnerText] = $e2.SelectSingleNode('String[2]|Integer|Boolean|null|Double|int-array|profileConditionsColors')
    }

    foreach ($entry in $src.serialized.serializableOrderedMap.SelectNodes('entry')) {
        $key = $entry.SelectSingleNode('String[1]').InnerText
        $val = $entry.SelectSingleNode('String[2]|Integer|Boolean|null|Double|int-array|profileConditionsColors')
        $entryCount++

        # ---- pass-through: token name labels, font styles, fonts -------------------
        if ($key.EndsWith('.name') -or $key.StartsWith('style.') -or
            $key.StartsWith('font.') -or $key -in @('editor.font', 'ui.view.titles.font', 'author.tags.font')) {
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.Append("`t`t`t")
            [void]$sb.AppendLine($val.OuterXml)
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- ui.dark.theme: variant-dependent boolean -------------------------------
        if ($key -eq 'ui.dark.theme') {
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.AppendLine("`t`t`t<Boolean>$($isDark.ToString().ToLower())</Boolean>")
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- int-array (ARGB int list) ----------------------------------------------
        if ($val.Name -eq 'int-array') {
            $roleList = $map.intArray[$key]
            if (-not $roleList) { $warn.Add("int-array key '$key' has no mapping - copied verbatim") }
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.AppendLine("`t`t`t<int-array>")
            if ($roleList) {
                for ($i = 0; $i -lt $val.SelectNodes('Integer').Count; $i++) {
                    $r = Resolve-Role $roleList[$i] $roles
                    $rgb = Convert-HexToRgb $r.Hex
                    $argb = Convert-RgbToArgbInt $rgb.R $rgb.G $rgb.B
                    [void]$sb.AppendLine("`t`t`t`t<Integer>$argb</Integer>")
                }
            } else {
                [void]$sb.Append($val.OuterXml)
            }
            [void]$sb.AppendLine("`t`t`t</int-array>")
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- profiling.colors (nested field structure) --------------------------------
        if ($val.Name -eq 'profileConditionsColors') {
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.AppendLine("`t`t`t<profileConditionsColors>")
            foreach ($field in $val.SelectNodes('field')) {
                $fname = $field.GetAttribute('name')
                $roleName = $map.profileColors[$fname]
                if (-not $roleName) { $warn.Add("profile field '$fname' has no mapping - copied verbatim"); continue }
                $r = Resolve-Role $roleName $roles
                $rgb = Convert-HexToRgb $r.Hex
                $argb = Convert-RgbToArgbInt $rgb.R $rgb.G $rgb.B
                [void]$sb.AppendLine("`t`t`t`t<field name=`"$fname`">")
                [void]$sb.AppendLine("`t`t`t`t`t<Integer>$argb</Integer>")
                [void]$sb.AppendLine("`t`t`t`t</field>")
            }
            [void]$sb.AppendLine("`t`t`t</profileConditionsColors>")
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- semicolon-separated color list --------------------------------------------
        if ($val.Name -eq 'String' -and $val.InnerText.Contains(';') -and $map.multiValue.ContainsKey($key)) {
            $roleList = $map.multiValue[$key]
            $mapped = for ($i = 0; $i -lt $roleList.Count; $i++) {
                $r = Resolve-Role $roleList[$i] $roles
                $rgb = Convert-HexToRgb $r.Hex
                "{0},{1},{2}" -f $rgb.R, $rgb.G, $rgb.B
            }
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.AppendLine("`t`t`t<String>$($mapped -join ';');</String>")
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- explicit key mapping -------------------------------------------------------
        if ($val.Name -eq 'String' -and $map['keys'].ContainsKey($key)) {
            $m = $map.keys[$key]
            $colorStr = if ($m -isnot [string] -and $m.xorStep) {
                $step = if ($isDark) { $m.xorStep.dark } else { $m.xorStep.light }
                Convert-ToXorStep $roles.base $step
            } else {
                Convert-ColorString $val.InnerText (Resolve-Role $m $roles)
            }
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.AppendLine("`t`t`t<String>$colorStr</String>")
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- syntax token colors: color.<DocType>.<N> ------------------------------------
        if ($val.Name -eq 'String' -and $key -match '^color\.(.+)\.(\d+)$' -and -not $key.EndsWith('.name')) {
            $docType = $Matches[1]; $idx = $Matches[2]
            $nameKey = "color.$docType.$idx.name"
            $tokenName = $null
            $nameVal = $keyIndex[$nameKey]
            if ($nameVal -and $nameVal.Name -eq 'String') { $tokenName = $nameVal.InnerText }
            $roleName = if ($tokenName -and $map.tokenNames.ContainsKey($tokenName)) { $map.tokenNames[$tokenName] } else { $map.tokenDefault }
            if (-not $tokenName) { $warn.Add("'$key' has no .name sibling - used tokenDefault") }
            $colorStr = Convert-ColorString $val.InnerText (Resolve-Role $roleName $roles)
            [void]$sb.AppendLine("`t`t<entry>")
            [void]$sb.AppendLine("`t`t`t<String>$key</String>")
            [void]$sb.AppendLine("`t`t`t<String>$colorStr</String>")
            [void]$sb.AppendLine("`t`t</entry>")
            continue
        }

        # ---- fallback: copy verbatim (Doubles, nulls, anything unmapped) ------------------
        if ($val.Name -eq 'String' -and (Test-ColorString $val.InnerText)) {
            $warn.Add("unmapped color key '$key' ('$($val.InnerText)') - copied verbatim")
        }
        [void]$sb.AppendLine("`t`t<entry>")
        [void]$sb.AppendLine("`t`t`t<String>$key</String>")
        [void]$sb.Append("`t`t`t")
        [void]$sb.AppendLine($val.OuterXml)
        [void]$sb.AppendLine("`t`t</entry>")
    }

    [void]$sb.AppendLine("`t</serializableOrderedMap>")
    [void]$sb.AppendLine('</serialized>')

    [System.IO.File]::WriteAllText($outPath, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))

    "[$($palette.name) - $($variant.label)] -> $outPath ($entryCount entries, dark=$isDark)"
    foreach ($w in $warn) { "  WARN: $w" }
}
