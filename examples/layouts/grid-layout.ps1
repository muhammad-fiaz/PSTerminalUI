<#
.SYNOPSIS
    Arranges widgets across a 2D constraint Grid supporting multi-cell spans and gaps.
.DESCRIPTION
    Uses New-PSTUIGrid with explicit row/column constraints, gap spacing, and RowSpan/ColumnSpan items.
    Expected Result: A spanned banner spanning 2 columns above two equal metric cards and a tall right column.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/layout
#>
[CmdletBinding()]
param(
    [Parameter()]
    [object]$Backend,

    [Parameter()]
    [int]$MaxFrames = 0
)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module -Name 'PSTUI')) {
    Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop
}

$app = New-PSTUIApplication -Title 'PSTUI - Grid Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $grid = New-PSTUIGrid -Rows @(
        (New-PSTUIConstraint -Length 4),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1)
    ) -Columns @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 22)
    ) -RowGap 1 -ColumnGap 1 -Items @(
        @{ Widget = (New-PSTUIPanel -Title 'Header (ColumnSpan=3)' -Child (New-PSTUITextWidget -Text '2D Constraint Grid Layout' -Alignment Center)); Row = 0; Column = 0; ColumnSpan = 3 },
        @{ Widget = (New-PSTUIPanel -Title 'Cell [1,0]' -Child (New-PSTUITextWidget -Text 'Metric A')); Row = 1; Column = 0 },
        @{ Widget = (New-PSTUIPanel -Title 'Cell [1,1]' -Child (New-PSTUITextWidget -Text 'Metric B')); Row = 1; Column = 1 },
        @{ Widget = (New-PSTUIPanel -Title 'Span Row [1..2,2]' -Child (New-PSTUITextWidget -Text "Sidebar`nRowSpan=2`nq: Quit")); Row = 1; Column = 2; RowSpan = 2 },
        @{ Widget = (New-PSTUIPanel -Title 'Bottom Span [2,0..1]' -Child (New-PSTUITextWidget -Text 'Wide Footer Widget (ColumnSpan=2)')); Row = 2; Column = 0; ColumnSpan = 2 }
    )
    $frame.RenderWidget($grid, $frame.Area)
}

Start-PSTUIApplication -Application $app
