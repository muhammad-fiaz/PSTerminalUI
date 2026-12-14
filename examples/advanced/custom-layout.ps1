<#
.SYNOPSIS
    Custom two-stage golden-ratio split helper composing New-PSTUILayout calculations cleanly.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'Advanced: Custom Layout Composition' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    # Use Ratio(62, 100) + Fill(1) for clean golden-ratio split.
    $primaryCols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @(
        (New-PSTUIConstraint -Numerator 62 -Denominator 100),
        (New-PSTUIConstraint -Fill 1)
    )
    $subRows = Split-PSTUILayout -Direction Vertical -Spacing 1 -Area $primaryCols[1] -Constraints @(
        (New-PSTUIConstraint -Numerator 62 -Denominator 100),
        (New-PSTUIConstraint -Fill 1)
    )
    $f.RenderWidget((New-PSTUIPanel -Title "Primary (~62%: $($primaryCols[0].Width) cols)" -Child (New-PSTUITextWidget -Text 'Hero Canvas')), $primaryCols[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'Secondary Top' -Child (New-PSTUITextWidget -Text 'Inspector')), $subRows[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'Secondary Bottom' -Child (New-PSTUITextWidget -Text 'Metadata | q exits')), $subRows[1])
}
Start-PSTUIApplication -Application $app
