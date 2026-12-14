---
title: Getting Started
description: Core mental model behind PSTUI immediate-mode UI views, responsive layout splits, and stateful widgets.
keywords:
  - PSTUI getting started
  - Model Update View PowerShell
  - responsive layout PowerShell
  - stateful widgets PSTUI
---

# Getting Started

PSTUI separates responsibilities into four predictable building blocks:

1. **Application & State**: Explicit PowerShell state hashtables or objects plus widget state holders (`PstuiListState`, `PstuiTableState`, `PstuiTextInputState`).
2. **Event Dispatch (`Update`)**: Processes `PstuiKeyEvent`, `PstuiMouseEvent`, `PstuiPasteEvent`, `PstuiResizeEvent`, and `PstuiTickEvent`.
3. **Layout Splits**: Divides `$frame.Area` into rectangles cleanly using `New-PSTUILayout` and `Split-PSTUILayout`.
4. **Widget Rendering (`View`)**: Renders widgets into calculated rectangles using `$frame.RenderWidget($widget, $rect)`.

## Combining Layout Splits with Widgets

```powershell
Import-Module .\PSTUI.psd1 -Force

$items = New-PSTUIList -Items @('Build Module', 'Run Pester', 'Build VitePress Docs') -Focused -HighlightSymbol '▶ '
$items.State.Select(0)

$app = New-PSTUIApplication -Title 'Getting Started' -State @{ List = $items } -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
    $null = $st.List.HandleEvent($ev, $st)
} -View {
    param($frame, $st)
    $layout = New-PSTUILayout -Direction Vertical -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $chunks = $layout.Split($frame.Area)

    $frame.RenderWidget((New-PSTUIPanel -Title 'Header' -Child (New-PSTUITextWidget -Text 'PSTUI Workspace' -Alignment Center)), $chunks[0])
    $frame.RenderWidget($st.List, $chunks[1])
    $frame.RenderWidget((New-PSTUIStatus -LeftText 'Up/Down: Select' -RightText 'q: Quit' -Level Info), $chunks[2])
}

Start-PSTUIApplication -Application $app
```

- Next: [Architecture Overview](/guide/architecture)
