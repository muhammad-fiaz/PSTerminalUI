<#
.SYNOPSIS
    Live Process Monitor displaying top OS processes sorted by memory in a navigable PSTUI Table.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$tbl = New-PSTUITable -Header @('PID', 'Process Name', 'Memory (MB)', 'CPU (s)') -Rows @() -Widths @(
    (New-PSTUIConstraint -Length 9), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Length 13), (New-PSTUIConstraint -Length 10)
) -Focused -HighlightSymbol '> ' -Block (New-PSTUIBlock -Title ' Process Monitor (r: Refresh | Up/Down: Select | q: Quit) ')
$tbl.State.Select(0)

$refreshProcs = {
    param($table)
    $table.Rows.Clear()
    $top = Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 25
    foreach ($p in $top) {
        $mem = [Math]::Round($p.WorkingSet64 / 1MB, 1)
        $cpu = if ($null -ne $p.CPU) { [Math]::Round($p.CPU, 1) } else { 0.0 }
        $table.Rows.Add([PstuiTableRow]::new([string[]]@("$($p.Id)", $p.ProcessName, "$mem", "$cpu")))
    }
}
& $refreshProcs $tbl

$state = @{ Table = $tbl; TotalProcesses = @(Get-Process).Count }
$app = New-PSTUIApplication -Title 'PSTUI - Process Monitor' -Backend $Backend -MaxFrames $MaxFrames -TickRateMs 1000 -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($e.Character -eq 'r') { & $refreshProcs $s.Table; $s.TotalProcesses = @(Get-Process).Count; return }
        $null = $s.Table.HandleEvent($e, $s)
    }
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget($s.Table, $rows[0])
    $f.RenderWidget((New-PSTUIStatus -LeftText "OS Processes: $($s.TotalProcesses) (Showing Top 25 by RAM)" -RightText 'r: Refresh | q: Exit'), $rows[1])
}
Start-PSTUIApplication -Application $app
