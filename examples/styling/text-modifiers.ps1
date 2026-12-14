<#
.SYNOPSIS
    Demonstrates incremental modifier inheritance and removal via Style.Patch.
.DESCRIPTION
    Creates a base bold style and selectively adds Underlined/Italic or removes Bold cleanly.
    Expected Result: Modifier comparison lines showing incremental Patch inheritance.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/styling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Text Modifiers' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $base = New-PSTerminalUIStyle -Foreground Cyan -Bold
    $added = $base.Patch((New-PSTerminalUIStyle -Underlined))
    $stripped = $base.Patch((New-PSTerminalUIStyle -Foreground Yellow -Italic -RemoveModifier Bold))

    $lines = @(
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content '1. Base: Bold Cyan' -Style $base))),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content '2. Patched (+Underlined): Bold + Underlined Cyan' -Style $added))),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content '3. Patched (-Bold +Italic): Italic Yellow' -Style $stripped)))
    )
    $frame.RenderWidget((New-PSTerminalUIParagraph -Text (New-PSTerminalUIText -Content $lines) -Block (New-PSTerminalUIBlock -Title 'Modifier Patching')), $frame.Area)
}
Start-PSTerminalUIApplication -Application $app
