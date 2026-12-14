---
title: Buffers and Frames
description: Cell buffer model, PstuiCell structure, boundary clipping, and PstuiFrame immediate rendering contract.
keywords:
  - PstuiBuffer
  - PstuiCell
  - PstuiFrame
  - boundary clipping terminal
---

# Buffers and Frames

## `PstuiCell`

Every cell in a buffer stores:

- `Symbol` (`[string]` grapheme cluster, defaulting to `' '`)
- `Fg`, `Bg`, and `UnderlineColor` (`[PstuiColor]`)
- `Modifier` (`[PstuiModifier]` flags)
- `DiffOption` (`None`, `Skip`, `ForcedWidth`) and `CachedWidth`

## `PstuiBuffer`

`PstuiBuffer` maintains a flat row-major array of cells over a `PstuiRect` area:

- **ASCII Fast Path**: `SetStringN` detects printable ASCII (`0x20..0x7E`) and writes cells directly without allocating grapheme enumerators.
- **Unicode Slow Path**: Uses `StringInfo.GetTextElementEnumerator` and `PstuiUnicode`, safely drops multi-column glyphs that overflow remaining bounds, attaches combining diacritics cleanly to the preceding cell, and resets covered trailing cells.
- **Zero-Allocation Diff**: Case-sensitive comparison (`-cne`) plus reference equality fast-paths (`[object]::ReferenceEquals`) ensure minimal terminal updates.

## `PstuiFrame`

Inside a `-View` callback, `PstuiFrame` exposes:

| Property / Method | Purpose |
| --- | --- |
| `$frame.Area` | Clipped viewport `PstuiRect` for the current frame |
| `$frame.Buffer` | Target back-buffer `PstuiBuffer` |
| `$frame.Theme` | Active `PstuiTheme` |
| `$frame.Capabilities` | Current `PstuiTerminalCapabilities` |
| `$frame.FrameCount` | Monotonic frame counter (`0`, `1`, ...) |
| `$frame.RenderWidget($w, $rect)` | Renders widget (calling `RenderInFrame` if supported) |
| `$frame.RenderStatefulWidget($w, $rect, $st)` | Renders explicit state object separately from widget config |
| `$frame.SetCursorPosition($x, $y)` | Defers hardware cursor positioning until post-flush |

- Continue to [Layouts & Constraints](/guide/layouts)
