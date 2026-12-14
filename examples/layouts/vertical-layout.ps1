<#
.SYNOPSIS
    Stacks header, expanding workspace, and footer rows vertically.
.DESCRIPTION
    Uses vertical Length, Fill, and Min constraints so the header and status footer stay fixed
    while the center region expands cleanly to fill any terminal height.
    Expected Result: Top bar (3 rows), main body filling remaining height, bottom footer (1 row).
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/layouts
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

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Vertical Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $layout = New-PSTerminalUILayout -Direction Vertical -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $rows = Split-PSTerminalUILayout -Layout $layout -Area $frame.Area

    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Top Header' -Child (New-PSTerminalUITextWidget -Text 'Vertical Stack Header' -Alignment Center)), $rows[0])
    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Expanding Body' -Child (New-PSTerminalUIParagraph -Text "Body height adapts automatically ($($rows[1].Height) rows)." -Wrap)), $rows[1])
    $frame.RenderWidget((New-PSTerminalUIStatus -LeftText "Area: $($frame.Area.Width)x$($frame.Area.Height)" -RightText 'q: Exit' -Level Info), $rows[2])
}

Start-PSTerminalUIApplication -Application $app
