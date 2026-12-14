---
title: Basic Widgets
description: Core structural and text widgets including Block, TextWidget, Paragraph, Spacer, Separator, and Clear with runnable examples.
keywords:
  - New-PSTerminalUIBlock
  - New-PSTerminalUIParagraph
  - New-PSTerminalUITextWidget
  - New-PSTerminalUISeparator Clear
---

# Basic Widgets

Basic widgets provide borders, formatted multi-line prose, spacing, horizontal/vertical rules, and rectangular clearing primitives.

## Complete Basic Widgets Example

Save as `basic-widgets.ps1` and run with `pwsh -NoProfile -File .\basic-widgets.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$state = @{ ScrollY = 0 }
$article = "PSTerminalUI Paragraph automatically wraps long lines across word boundaries.`n`nSecond paragraph supports vertical scrolling (`$ScrollY) inside any Block.`n`nPress Up/Down to scroll or q to quit."

$app = New-PSTerminalUIApplication -Title 'Basic Widgets Demo' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PsterminalUiKey]::Down) { $st.ScrollY++ }
        if ($ev.Key -eq [PsterminalUiKey]::Up -and $st.ScrollY -gt 0) { $st.ScrollY-- }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 1),
        (New-PSTerminalUIConstraint -Length 1),
        (New-PSTerminalUIConstraint -Fill 1)
    )

    $banner = New-PSTerminalUITextWidget -Text 'PSTerminalUI Basic Widgets Showcase' -Alignment Center -Style (New-PSTerminalUIStyle -Foreground Cyan -Bold)
    $rule = New-PSTerminalUISeparator -Orientation Horizontal -Label 'Paragraph Body' -LabelAlignment Left -Style (New-PSTerminalUIStyle -Foreground DarkGray)
    $block = New-PSTerminalUIBlock -Title ' Article ' -BottomTitle " ScrollY: $($st.ScrollY) | Up/Down/q " -BorderType Rounded -Padding (New-PSTerminalUIPadding -Uniform 1)
    $para = New-PSTerminalUIParagraph -Text $article -Wrap -ScrollY $st.ScrollY -Block $block

    $frame.RenderWidget($banner, $rows[0])
    $frame.RenderWidget($rule, $rows[1])
    $frame.RenderWidget($para, $rows[2])
}

Start-PSTerminalUIApplication -Application $app
```

## Widget Summary

- **`Block` (`New-PSTerminalUIBlock`)**: Renders box borders (`Plain`, `Rounded`, `Double`, `Thick`, dashed, quadrant, or `Ascii`), top and bottom titles, drop shadow (`-Shadow`), and inner `Padding`. Compute interior coordinates cleanly using `$block.Inner($area)`.
- **`TextWidget` (`New-PSTerminalUITextWidget`)**: Fast single or multi-line aligned text renderer.
- **`Paragraph` (`New-PSTerminalUIParagraph`)**: Supports `-Wrap` word reflow, alignment, scrolling (`-ScrollX`, `-ScrollY`), and enclosing `-Block`.
- **`Separator` (`New-PSTerminalUISeparator`)**: Renders horizontal (`─`) or vertical (`│`) dividers with optional aligned labels.
- **`Spacer` (`New-PSTerminalUISpacer`)**: Reserves empty cells inside rows or columns without drawing symbols.
- **`Clear` (`New-PSTerminalUIClear`)**: Clears a rectangular area cleanly (essential beneath floating popups).

- Related: [Layout Widgets](/widgets/layout) · [Styling & Colors](/guide/styling)
