<#
.SYNOPSIS
    Builds a custom reusable widget implementing Render($area, $buffer) using only PSTerminalUI's public API.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/widgets
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

function New-HeatmapWidget {
    param([string]$Title = 'Activity Heatmap', [int[]]$Values = @(0, 1, 2, 3, 4, 2, 3, 1, 4, 2))
    $widget = [PSCustomObject]@{ Title = $Title; Values = $Values }
    $widget | Add-Member -MemberType ScriptMethod -Name Render -Value {
        param($area, $buffer)
        $blk = New-PSTerminalUIBlock -Title $this.Title -BorderType Rounded
        $blk.Render($area, $buffer)
        $inner = $blk.Inner($area)
        if ($inner.IsEmpty()) { return }
        $glyphs = @('░', '▒', '▓', '█', '█')
        $colors = @('DarkGray', 'Cyan', 'Green', 'Yellow', 'Red')
        $x = $inner.X
        foreach ($v in $this.Values) {
            if (($x + 2) -gt $inner.Right()) { break }
            $lvl = [Math]::Clamp($v, 0, 4)
            $null = $buffer.SetStringN($x, $inner.Y, ($glyphs[$lvl] * 2), 2, (New-PSTerminalUIStyle -Foreground $colors[$lvl]))
            $x += 3
        }
    }
    return $widget
}

$heatmap = New-HeatmapWidget -Title ' Weekly Intensity Heatmap '
$app = New-PSTerminalUIApplication -Title 'Advanced: Custom Widget' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget($heatmap, (New-PSTerminalUIRect $f.Area.X $f.Area.Y $f.Area.Width ([Math]::Min(4, $f.Area.Height))))
}
Start-PSTerminalUIApplication -Application $app
