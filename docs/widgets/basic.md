---
title: Basic Widgets
description: Core structural and text widgets including Block, TextWidget, Paragraph, Spacer, Separator, and Clear with runnable examples.
keywords:
  - New-PSTUIBlock
  - New-PSTUIParagraph
  - New-PSTUITextWidget
  - New-PSTUISeparator Clear
---

# Basic Widgets

Basic widgets provide borders, formatted multi-line prose, spacing, horizontal/vertical rules, and rectangular clearing primitives.

## Complete Basic Widgets Example

Save as `basic-widgets.ps1` and run with `pwsh -NoProfile -File .\basic-widgets.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$state = @{ ScrollY = 0 }
$article = "PSTUI Paragraph automatically wraps long lines across word boundaries.`n`nSecond paragraph supports vertical scrolling (`$ScrollY) inside any Block.`n`nPress Up/Down to scroll or q to quit."

$app = New-PSTUIApplication -Title 'Basic Widgets Demo' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PstuiKey]::Down) { $st.ScrollY++ }
        if ($ev.Key -eq [PstuiKey]::Up -and $st.ScrollY -gt 0) { $st.ScrollY-- }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 1),
        (New-PSTUIConstraint -Length 1),
        (New-PSTUIConstraint -Fill 1)
    )

    $banner = New-PSTUITextWidget -Text 'PSTUI Basic Widgets Showcase' -Alignment Center -Style (New-PSTUIStyle -Foreground Cyan -Bold)
    $rule = New-PSTUISeparator -Orientation Horizontal -Label 'Paragraph Body' -LabelAlignment Left -Style (New-PSTUIStyle -Foreground DarkGray)
    $block = New-PSTUIBlock -Title ' Article ' -BottomTitle " ScrollY: $($st.ScrollY) | Up/Down/q " -BorderType Rounded -Padding (New-PSTUIPadding -Uniform 1)
    $para = New-PSTUIParagraph -Text $article -Wrap -ScrollY $st.ScrollY -Block $block

    $frame.RenderWidget($banner, $rows[0])
    $frame.RenderWidget($rule, $rows[1])
    $frame.RenderWidget($para, $rows[2])
}

Start-PSTUIApplication -Application $app
```

## Widget Summary

- **`Block` (`New-PSTUIBlock`)**: Renders box borders (`Plain`, `Rounded`, `Double`, `Thick`, dashed, quadrant, or `Ascii`), top and bottom titles, drop shadow (`-Shadow`), and inner `Padding`. Compute interior coordinates cleanly using `$block.Inner($area)`.
- **`TextWidget` (`New-PSTUITextWidget`)**: Fast single or multi-line aligned text renderer.
- **`Paragraph` (`New-PSTUIParagraph`)**: Supports `-Wrap` word reflow, alignment, scrolling (`-ScrollX`, `-ScrollY`), and enclosing `-Block`.
- **`Separator` (`New-PSTUISeparator`)**: Renders horizontal (`─`) or vertical (`│`) dividers with optional aligned labels.
- **`Spacer` (`New-PSTUISpacer`)**: Reserves empty cells inside rows or columns without drawing symbols.
- **`Clear` (`New-PSTUIClear`)**: Clears a rectangular area cleanly (essential beneath floating popups).

- Related: [Layout Widgets](/widgets/layout) · [Styling & Colors](/guide/styling)
