---
title: Tabbed Developer Dashboard Tutorial
description: Build a multi-tab developer workspace dashboard switching views dynamically across workspace telemetry, simulated checks, and PowerShell runtime info.
keywords:
  - PowerShell tabbed dashboard TUI
  - New-PSTerminalUITabs ProgressBar tutorial
  - multi view PSTerminalUI layout
  - developer console dashboard
---

# Building a Tabbed Developer Dashboard

Applications frequently need multiple top-level screens cleanly accessible without crowding a single viewport. This tutorial combines `New-PSTerminalUITabs`, conditional view switching, live module/file discovery, `New-PSTerminalUIProgressBar`, and semantic status footers.

## Complete Runnable Implementation

Save as `dev-dashboard.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$workspaceRoot = (Get-Location).Path
$srcFilesCount = @(Get-ChildItem $workspaceRoot -Recurse -Filter '*.ps1' -ErrorAction SilentlyContinue).Count
$exportedCount = (Get-Command -Module PSTerminalUI).Count

$tabs = New-PSTerminalUITabs -Titles @('Workspace', 'Pipeline (Simulated)', 'Runtime') -Focused -Block (New-PSTerminalUIBlock -Title ' PSTerminalUI Developer Dashboard ')
$state = @{
    Tabs        = $tabs
    SimProgress = 82.0
}

$app = New-PSTerminalUIApplication -Title 'Developer Dashboard' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) {
            return 'Quit'
        }
        $null = $st.Tabs.HandleEvent($ev, $st)
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )

    $frame.RenderWidget($st.Tabs, $rows[0])

    switch ($st.Tabs.SelectedIndex) {
        0 {
            $summary = "Workspace: $workspaceRoot`nDetected .ps1 Scripts: $srcFilesCount`nPSTerminalUI Exported Cmdlets: $exportedCount"
            $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Workspace Metrics (Live)' -Child (New-PSTerminalUIParagraph -Text $summary -Wrap)), $rows[1])
        }
        1 {
            $sub = Split-PSTerminalUILayout -Direction Vertical -Area $rows[1] -Constraints @(
                (New-PSTerminalUIConstraint -Length 3),
                (New-PSTerminalUIConstraint -Fill 1)
            )
            $frame.RenderWidget((New-PSTerminalUIProgressBar -Percent $st.SimProgress -Label 'Simulated Check Progress'), $sub[0])
            $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Stages (Simulated)' -Child (New-PSTerminalUIParagraph -Text "1. Manifest Check [Pass]`n2. Static Analysis [Pass]`n3. Test Runner [Active]")), $sub[1])
        }
        default {
            $caps = Get-PSTerminalUICapability
            $envText = "PowerShell: $($PSVersionTable.PSVersion)`nOS: $($caps.OperatingSystem)`nColorDepth: $($caps.ColorDepth)`nUnicode: $($caps.SupportsUnicode)"
            $frame.RenderWidget((New-PSTerminalUIPanel -Title 'PowerShell Runtime' -Child (New-PSTerminalUIParagraph -Text $envText -Wrap)), $rows[1])
        }
    }

    $status = New-PSTerminalUIStatus -LeftText "Tab: $($st.Tabs.Titles[$st.Tabs.SelectedIndex])" -RightText 'Left/Right: Switch Tab | q: Quit' -Level Info
    $frame.RenderWidget($status, $rows[2])
}

Start-PSTerminalUIApplication -Application $app
```

## Keyboard Interaction & Running

```powershell
pwsh -NoProfile -File .\dev-dashboard.ps1
```

- **`Left` / `Right`**: Switches `$tabs.SelectedIndex`, immediately painting the matching screen branch in `-View`.
- **`q` / `Esc`**: Quits cleanly and restores console state.

- Explore related topics: [Responsive Layouts](/guide/responsive-layouts) · [Custom Themes](/guide/themes)
