<#
.SYNOPSIS
    Demonstrates incremental modifier inheritance and removal via Style.Patch.
.DESCRIPTION
    Creates a base bold style and selectively adds Underlined/Italic or removes Bold cleanly.
    Expected Result: Modifier comparison lines showing incremental Patch inheritance.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/styling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Text Modifiers' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $base = New-PSTUIStyle -Foreground Cyan -Bold
    $added = $base.Patch((New-PSTUIStyle -Underlined))
    $stripped = $base.Patch((New-PSTUIStyle -Foreground Yellow -Italic -RemoveModifier Bold))

    $lines = @(
        (New-PSTUILine -Spans @((New-PSTUISpan -Content '1. Base: Bold Cyan' -Style $base))),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content '2. Patched (+Underlined): Bold + Underlined Cyan' -Style $added))),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content '3. Patched (-Bold +Italic): Italic Yellow' -Style $stripped)))
    )
    $frame.RenderWidget((New-PSTUIParagraph -Text (New-PSTUIText -Content $lines) -Block (New-PSTUIBlock -Title 'Modifier Patching')), $frame.Area)
}
Start-PSTUIApplication -Application $app
