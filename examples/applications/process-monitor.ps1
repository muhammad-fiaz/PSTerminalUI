<#
.SYNOPSIS
    Live Process Monitor displaying top OS processes sorted by memory in a navigable PSTerminalUI Table.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$tbl = New-PSTerminalUITable -Header @('PID', 'Process Name', 'Memory (MB)', 'CPU (s)') -Rows @() -Widths @(
    (New-PSTerminalUIConstraint -Length 9), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 13), (New-PSTerminalUIConstraint -Length 10)
) -Focused -HighlightSymbol '> ' -Block (New-PSTerminalUIBlock -Title ' Process Monitor (r: Refresh | Up/Down: Select | q: Quit) ')
$tbl.State.Select(0)

$refreshProcs = {
    param($table)
    $table.Rows.Clear()
    $top = Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 25
    foreach ($p in $top) {
        $mem = [Math]::Round($p.WorkingSet64 / 1MB, 1)
        $cpu = if ($null -ne $p.CPU) { [Math]::Round($p.CPU, 1) } else { 0.0 }
        $table.Rows.Add([PsterminalUiTableRow]::new([string[]]@("$($p.Id)", $p.ProcessName, "$mem", "$cpu")))
    }
}
& $refreshProcs $tbl

$state = @{ Table = $tbl; TotalProcesses = @(Get-Process).Count }
$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Process Monitor' -Backend $Backend -MaxFrames $MaxFrames -TickRateMs 1000 -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($e.Character -eq 'r') { & $refreshProcs $s.Table; $s.TotalProcesses = @(Get-Process).Count; return }
        $null = $s.Table.HandleEvent($e, $s)
    }
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget($s.Table, $rows[0])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "OS Processes: $($s.TotalProcesses) (Showing Top 25 by RAM)" -RightText 'r: Refresh | q: Exit'), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
