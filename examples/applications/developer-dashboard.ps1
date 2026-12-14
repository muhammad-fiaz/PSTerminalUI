<#
.SYNOPSIS
    Multi-tabbed Developer Dashboard inspecting local workspace stats and simulated build pipelines.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$srcCount = @(Get-ChildItem (Join-Path $repoRoot 'src') -Recurse -Filter '*.ps1' -ErrorAction SilentlyContinue).Count
$testCount = @(Get-ChildItem (Join-Path $repoRoot 'tests') -Recurse -Filter '*.Tests.ps1' -ErrorAction SilentlyContinue).Count
$tabs = New-PSTerminalUITabs -Titles @('Workspace', 'Checks (Simulated)', 'Environment') -Focused -Block (New-PSTerminalUIBlock -Title ' PSTerminalUI Developer Dashboard ')
$state = @{ Tabs = $tabs; SimProgress = 82.0 }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Developer Dashboard' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $s.Tabs.HandleEvent($e, $s)
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget($s.Tabs, $rows[0])

    switch ($s.Tabs.SelectedIndex) {
        0 {
            $body = "Workspace Root: $repoRoot`nSource Files (.ps1): $srcCount`nPester Test Files: $testCount`nExported Commands: $((Get-Command -Module PSTerminalUI).Count)"
            $f.RenderWidget((New-PSTerminalUIPanel -Title 'Repository Metrics (Live)' -Child (New-PSTerminalUIParagraph -Text $body -Wrap)), $rows[1])
        }
        1 {
            $sub = Split-PSTerminalUILayout -Direction Vertical -Area $rows[1] -Constraints @((New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Fill 1))
            $f.RenderWidget((New-PSTerminalUIProgressBar -Percent $s.SimProgress -Label 'Simulated Pipeline Suite'), $sub[0])
            $f.RenderWidget((New-PSTerminalUIPanel -Title 'Stages (Simulated)' -Child (New-PSTerminalUIParagraph -Text "1. Manifest Check [Pass]`n2. PSSA Analysis [Pass]`n3. Pester Suite [Running]")), $sub[1])
        }
        default {
            $caps = Get-PSTerminalUICapability
            $f.RenderWidget((New-PSTerminalUIPanel -Title 'PowerShell Runtime' -Child (New-PSTerminalUIParagraph -Text "PSVersion: $($PSVersionTable.PSVersion)`nOS: $($caps.OperatingSystem)`nColorDepth: $($caps.ColorDepth)")), $rows[1])
        }
    }
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "Tab: $($s.Tabs.Titles[$s.Tabs.SelectedIndex])" -RightText 'Left/Right: Switch Tab | q: Quit' -Level Info), $rows[2])
}
Start-PSTerminalUIApplication -Application $app
