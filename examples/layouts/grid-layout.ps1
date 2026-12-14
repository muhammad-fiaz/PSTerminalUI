<#
.SYNOPSIS
    Arranges widgets across a 2D constraint Grid supporting multi-cell spans and gaps.
.DESCRIPTION
    Uses New-PSTerminalUIGrid with explicit row/column constraints, gap spacing, and RowSpan/ColumnSpan items.
    Expected Result: A spanned banner spanning 2 columns above two equal metric cards and a tall right column.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/layout
#>
[CmdletBinding()]
param(
    [Parameter()]
    [object]$Backend,

    [Parameter()]
    [int]$MaxFrames = 0
)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module -Name 'PSTerminalUI')) {
    Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop
}

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Grid Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $grid = New-PSTerminalUIGrid -Rows @(
        (New-PSTerminalUIConstraint -Length 4),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1)
    ) -Columns @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 22)
    ) -RowGap 1 -ColumnGap 1 -Items @(
        @{ Widget = (New-PSTerminalUIPanel -Title 'Header (ColumnSpan=3)' -Child (New-PSTerminalUITextWidget -Text '2D Constraint Grid Layout' -Alignment Center)); Row = 0; Column = 0; ColumnSpan = 3 },
        @{ Widget = (New-PSTerminalUIPanel -Title 'Cell [1,0]' -Child (New-PSTerminalUITextWidget -Text 'Metric A')); Row = 1; Column = 0 },
        @{ Widget = (New-PSTerminalUIPanel -Title 'Cell [1,1]' -Child (New-PSTerminalUITextWidget -Text 'Metric B')); Row = 1; Column = 1 },
        @{ Widget = (New-PSTerminalUIPanel -Title 'Span Row [1..2,2]' -Child (New-PSTerminalUITextWidget -Text "Sidebar`nRowSpan=2`nq: Quit")); Row = 1; Column = 2; RowSpan = 2 },
        @{ Widget = (New-PSTerminalUIPanel -Title 'Bottom Span [2,0..1]' -Child (New-PSTerminalUITextWidget -Text 'Wide Footer Widget (ColumnSpan=2)')); Row = 2; Column = 0; ColumnSpan = 2 }
    )
    $frame.RenderWidget($grid, $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
