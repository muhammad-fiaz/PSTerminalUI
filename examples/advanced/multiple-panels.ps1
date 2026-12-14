<#
.SYNOPSIS
    Orchestrates 4 synchronized sibling panels with focused active-border highlighting.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/layout
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'Advanced: Multiple Panels' -Backend $Backend -MaxFrames $MaxFrames -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('p1', 'p2', 'p3', 'p4'))
} -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s, $a)
    $t = $f.Theme
    $ids = @('p1', 'p2', 'p3', 'p4')
    $gridItems = for ($i = 0; $i -lt 4; $i++) {
        $active = $a.Focus.IsFocused($ids[$i])
        $bSt = if ($active) { $t.BorderFocused } else { $t.Border }
        $pnl = New-PSTUIPanel -Title "Pane $($ids[$i].ToUpper()) $(if ($active) { '(Active)' })" -BorderStyle $bSt -Child (New-PSTUITextWidget -Text "Press Tab to move active focus")
        @{ Widget = $pnl; Row = [int][Math]::Floor($i / 2); Column = ($i % 2) }
    }
    $grid = New-PSTUIGrid -Rows @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1)) -Columns @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1)) -RowGap 1 -ColumnGap 1 -Items $gridItems
    $f.RenderWidget($grid, $f.Area)
}
Start-PSTUIApplication -Application $app
