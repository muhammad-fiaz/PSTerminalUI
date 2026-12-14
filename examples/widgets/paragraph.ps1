<#
.SYNOPSIS
    Demonstrates word wrapping and vertical scrolling in New-PSTerminalUIParagraph.
.DESCRIPTION
    Press Up/Down arrows to scroll multi-line wrapped text inside a framed panel.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/basic
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ ScrollY = 0 }
$body = "Line 1: PSTerminalUI wraps prose along word boundaries automatically.`nLine 2: Press Down arrow to increase ScrollY.`nLine 3: Rich styled spans and CJK characters align cleanly.`nLine 4: Clipping prevents text from crossing borders.`nLine 5: Press q or Esc to exit."
$app = New-PSTerminalUIApplication -Title 'Widget: Paragraph' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($e.Key -eq [PsterminalUiKey]::Down) { $s.ScrollY++ }
        if ($e.Key -eq [PsterminalUiKey]::Up -and $s.ScrollY -gt 0) { $s.ScrollY-- }
    }
} -View {
    param($f, $s)
    $p = New-PSTerminalUIParagraph -Text $body -Wrap -ScrollY $s.ScrollY -Block (New-PSTerminalUIBlock -Title " Paragraph (ScrollY=$($s.ScrollY)) " -BorderType Rounded)
    $f.RenderWidget($p, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
