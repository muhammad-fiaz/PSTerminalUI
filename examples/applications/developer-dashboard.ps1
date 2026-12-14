<#
.SYNOPSIS
    Multi-tabbed Developer Dashboard inspecting local workspace stats and simulated build pipelines.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$srcCount = @(Get-ChildItem (Join-Path $repoRoot 'src') -Recurse -Filter '*.ps1' -ErrorAction SilentlyContinue).Count
$testCount = @(Get-ChildItem (Join-Path $repoRoot 'tests') -Recurse -Filter '*.Tests.ps1' -ErrorAction SilentlyContinue).Count
$tabs = New-PSTUITabs -Titles @('Workspace', 'Checks (Simulated)', 'Environment') -Focused -Block (New-PSTUIBlock -Title ' PSTUI Developer Dashboard ')
$state = @{ Tabs = $tabs; SimProgress = 82.0 }

$app = New-PSTUIApplication -Title 'PSTUI - Developer Dashboard' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $s.Tabs.HandleEvent($e, $s)
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget($s.Tabs, $rows[0])

    switch ($s.Tabs.SelectedIndex) {
        0 {
            $body = "Workspace Root: $repoRoot`nSource Files (.ps1): $srcCount`nPester Test Files: $testCount`nExported Commands: $((Get-Command -Module PSTUI).Count)"
            $f.RenderWidget((New-PSTUIPanel -Title 'Repository Metrics (Live)' -Child (New-PSTUIParagraph -Text $body -Wrap)), $rows[1])
        }
        1 {
            $sub = Split-PSTUILayout -Direction Vertical -Area $rows[1] -Constraints @((New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Fill 1))
            $f.RenderWidget((New-PSTUIProgressBar -Percent $s.SimProgress -Label 'Simulated Pipeline Suite'), $sub[0])
            $f.RenderWidget((New-PSTUIPanel -Title 'Stages (Simulated)' -Child (New-PSTUIParagraph -Text "1. Manifest Check [Pass]`n2. PSSA Analysis [Pass]`n3. Pester Suite [Running]")), $sub[1])
        }
        default {
            $caps = Get-PSTUICapability
            $f.RenderWidget((New-PSTUIPanel -Title 'PowerShell Runtime' -Child (New-PSTUIParagraph -Text "PSVersion: $($PSVersionTable.PSVersion)`nOS: $($caps.OperatingSystem)`nColorDepth: $($caps.ColorDepth)")), $rows[1])
        }
    }
    $f.RenderWidget((New-PSTUIStatus -LeftText "Tab: $($s.Tabs.Titles[$s.Tabs.SelectedIndex])" -RightText 'Left/Right: Switch Tab | q: Quit' -Level Info), $rows[2])
}
Start-PSTUIApplication -Application $app
