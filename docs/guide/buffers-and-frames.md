---
title: Buffers and Frames
description: Cell buffer model, PsterminalUiCell structure, boundary clipping, and PsterminalUiFrame immediate rendering contract.
keywords:
  - PsterminalUiBuffer
  - PsterminalUiCell
  - PsterminalUiFrame
  - boundary clipping terminal
---

# Buffers and Frames

## `PsterminalUiCell`

Every cell in a buffer stores:

- `Symbol` (`[string]` grapheme cluster, defaulting to `' '`)
- `Fg`, `Bg`, and `UnderlineColor` (`[PsterminalUiColor]`)
- `Modifier` (`[PsterminalUiModifier]` flags)
- `DiffOption` (`None`, `Skip`, `ForcedWidth`) and `CachedWidth`

## `PsterminalUiBuffer`

`PsterminalUiBuffer` maintains a flat row-major array of cells over a `PsterminalUiRect` area:

- **ASCII Fast Path**: `SetStringN` detects printable ASCII (`0x20..0x7E`) and writes cells directly without allocating grapheme enumerators.
- **Unicode Slow Path**: Uses `StringInfo.GetTextElementEnumerator` and `PsterminalUiUnicode`, safely drops multi-column glyphs that overflow remaining bounds, attaches combining diacritics cleanly to the preceding cell, and resets covered trailing cells.
- **Zero-Allocation Diff**: Case-sensitive comparison (`-cne`) plus reference equality fast-paths (`[object]::ReferenceEquals`) ensure minimal terminal updates.

## `PsterminalUiFrame`

Inside a `-View` callback, `PsterminalUiFrame` exposes:

| Property / Method | Purpose |
| --- | --- |
| `$frame.Area` | Clipped viewport `PsterminalUiRect` for the current frame |
| `$frame.Buffer` | Target back-buffer `PsterminalUiBuffer` |
| `$frame.Theme` | Active `PsterminalUiTheme` |
| `$frame.Capabilities` | Current `PsterminalUiTerminalCapabilities` |
| `$frame.FrameCount` | Monotonic frame counter (`0`, `1`, ...) |
| `$frame.RenderWidget($w, $rect)` | Renders widget (calling `RenderInFrame` if supported) |
| `$frame.RenderStatefulWidget($w, $rect, $st)` | Renders explicit state object separately from widget config |
| `$frame.SetCursorPosition($x, $y)` | Defers hardware cursor positioning until post-flush |

- Continue to [Layouts & Constraints](/guide/layouts)
