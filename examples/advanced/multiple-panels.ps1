<#
.SYNOPSIS
    Orchestrates 4 synchronized sibling panels with focused active-border highlighting.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/layout
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'Advanced: Multiple Panels' -Backend $Backend -MaxFrames $MaxFrames -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('p1', 'p2', 'p3', 'p4'))
} -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s, $a)
    $t = $f.Theme
    $ids = @('p1', 'p2', 'p3', 'p4')
    $gridItems = for ($i = 0; $i -lt 4; $i++) {
        $active = $a.Focus.IsFocused($ids[$i])
        $bSt = if ($active) { $t.BorderFocused } else { $t.Border }
        $pnl = New-PSTerminalUIPanel -Title "Pane $($ids[$i].ToUpper()) $(if ($active) { '(Active)' })" -BorderStyle $bSt -Child (New-PSTerminalUITextWidget -Text "Press Tab to move active focus")
        @{ Widget = $pnl; Row = [int][Math]::Floor($i / 2); Column = ($i % 2) }
    }
    $grid = New-PSTerminalUIGrid -Rows @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1)) -Columns @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1)) -RowGap 1 -ColumnGap 1 -Items $gridItems
    $f.RenderWidget($grid, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
