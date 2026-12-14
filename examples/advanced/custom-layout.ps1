<#
.SYNOPSIS
    Custom two-stage golden-ratio split helper composing New-PSTerminalUILayout calculations cleanly.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'Advanced: Custom Layout Composition' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    # Use Ratio(62, 100) + Fill(1) for clean golden-ratio split.
    $primaryCols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @(
        (New-PSTerminalUIConstraint -Numerator 62 -Denominator 100),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $subRows = Split-PSTerminalUILayout -Direction Vertical -Spacing 1 -Area $primaryCols[1] -Constraints @(
        (New-PSTerminalUIConstraint -Numerator 62 -Denominator 100),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $f.RenderWidget((New-PSTerminalUIPanel -Title "Primary (~62%: $($primaryCols[0].Width) cols)" -Child (New-PSTerminalUITextWidget -Text 'Hero Canvas')), $primaryCols[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Secondary Top' -Child (New-PSTerminalUITextWidget -Text 'Inspector')), $subRows[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Secondary Bottom' -Child (New-PSTerminalUITextWidget -Text 'Metadata | q exits')), $subRows[1])
}
Start-PSTerminalUIApplication -Application $app
