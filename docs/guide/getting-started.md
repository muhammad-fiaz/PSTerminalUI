---
title: Getting Started
description: Core mental model behind PSTerminalUI immediate-mode UI views, responsive layout splits, and stateful widgets.
keywords:
  - PSTerminalUI getting started
  - Model Update View PowerShell
  - responsive layout PowerShell
  - stateful widgets PSTerminalUI
---

# Getting Started

PSTerminalUI separates responsibilities into four predictable building blocks:

1. **Application & State**: Explicit PowerShell state hashtables or objects plus widget state holders (`PsterminalUiListState`, `PsterminalUiTableState`, `PsterminalUiTextInputState`).
2. **Event Dispatch (`Update`)**: Processes `PsterminalUiKeyEvent`, `PsterminalUiMouseEvent`, `PsterminalUiPasteEvent`, `PsterminalUiResizeEvent`, and `PsterminalUiTickEvent`.
3. **Layout Splits**: Divides `$frame.Area` into rectangles cleanly using `New-PSTerminalUILayout` and `Split-PSTerminalUILayout`.
4. **Widget Rendering (`View`)**: Renders widgets into calculated rectangles using `$frame.RenderWidget($widget, $rect)`.

## Combining Layout Splits with Widgets

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$items = New-PSTerminalUIList -Items @('Build Module', 'Run Pester', 'Build VitePress Docs') -Focused -HighlightSymbol '▶ '
$items.State.Select(0)

$app = New-PSTerminalUIApplication -Title 'Getting Started' -State @{ List = $items } -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
    $null = $st.List.HandleEvent($ev, $st)
} -View {
    param($frame, $st)
    $layout = New-PSTerminalUILayout -Direction Vertical -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $chunks = $layout.Split($frame.Area)

    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Header' -Child (New-PSTerminalUITextWidget -Text 'PSTerminalUI Workspace' -Alignment Center)), $chunks[0])
    $frame.RenderWidget($st.List, $chunks[1])
    $frame.RenderWidget((New-PSTerminalUIStatus -LeftText 'Up/Down: Select' -RightText 'q: Quit' -Level Info), $chunks[2])
}

Start-PSTerminalUIApplication -Application $app
```

- Next: [Architecture Overview](/guide/architecture)
