---
title: Tabbed Developer Dashboard Tutorial
description: Build a multi-tab developer workspace dashboard switching views dynamically across workspace telemetry, simulated checks, and PowerShell runtime info.
keywords:
  - PowerShell tabbed dashboard TUI
  - New-PSTUITabs ProgressBar tutorial
  - multi view PSTUI layout
  - developer console dashboard
---

# Building a Tabbed Developer Dashboard

Applications frequently need multiple top-level screens cleanly accessible without crowding a single viewport. This tutorial combines `New-PSTUITabs`, conditional view switching, live module/file discovery, `New-PSTUIProgressBar`, and semantic status footers.

## Complete Runnable Implementation

Save as `dev-dashboard.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$workspaceRoot = (Get-Location).Path
$srcFilesCount = @(Get-ChildItem $workspaceRoot -Recurse -Filter '*.ps1' -ErrorAction SilentlyContinue).Count
$exportedCount = (Get-Command -Module PSTUI).Count

$tabs = New-PSTUITabs -Titles @('Workspace', 'Pipeline (Simulated)', 'Runtime') -Focused -Block (New-PSTUIBlock -Title ' PSTUI Developer Dashboard ')
$state = @{
    Tabs        = $tabs
    SimProgress = 82.0
}

$app = New-PSTUIApplication -Title 'Developer Dashboard' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) {
            return 'Quit'
        }
        $null = $st.Tabs.HandleEvent($ev, $st)
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )

    $frame.RenderWidget($st.Tabs, $rows[0])

    switch ($st.Tabs.SelectedIndex) {
        0 {
            $summary = "Workspace: $workspaceRoot`nDetected .ps1 Scripts: $srcFilesCount`nPSTUI Exported Cmdlets: $exportedCount"
            $frame.RenderWidget((New-PSTUIPanel -Title 'Workspace Metrics (Live)' -Child (New-PSTUIParagraph -Text $summary -Wrap)), $rows[1])
        }
        1 {
            $sub = Split-PSTUILayout -Direction Vertical -Area $rows[1] -Constraints @(
                (New-PSTUIConstraint -Length 3),
                (New-PSTUIConstraint -Fill 1)
            )
            $frame.RenderWidget((New-PSTUIProgressBar -Percent $st.SimProgress -Label 'Simulated Check Progress'), $sub[0])
            $frame.RenderWidget((New-PSTUIPanel -Title 'Stages (Simulated)' -Child (New-PSTUIParagraph -Text "1. Manifest Check [Pass]`n2. Static Analysis [Pass]`n3. Test Runner [Active]")), $sub[1])
        }
        default {
            $caps = Get-PSTUICapability
            $envText = "PowerShell: $($PSVersionTable.PSVersion)`nOS: $($caps.OperatingSystem)`nColorDepth: $($caps.ColorDepth)`nUnicode: $($caps.SupportsUnicode)"
            $frame.RenderWidget((New-PSTUIPanel -Title 'PowerShell Runtime' -Child (New-PSTUIParagraph -Text $envText -Wrap)), $rows[1])
        }
    }

    $status = New-PSTUIStatus -LeftText "Tab: $($st.Tabs.Titles[$st.Tabs.SelectedIndex])" -RightText 'Left/Right: Switch Tab | q: Quit' -Level Info
    $frame.RenderWidget($status, $rows[2])
}

Start-PSTUIApplication -Application $app
```

## Keyboard Interaction & Running

```powershell
pwsh -NoProfile -File .\dev-dashboard.ps1
```

- **`Left` / `Right`**: Switches `$tabs.SelectedIndex`, immediately painting the matching screen branch in `-View`.
- **`q` / `Esc`**: Quits cleanly and restores console state.

- Explore related topics: [Responsive Layouts](/guide/responsive-layouts) · [Custom Themes](/guide/themes)
