---
title: Rendering Engine
description: Double-buffered immediate rendering pipeline, buffer diffing algorithm, cursor elision, and viewport clearing strategies.
keywords:
  - PSTerminalUI rendering engine
  - double buffer diff
  - differential terminal output
  - cursor optimization ANSI
---

# Rendering Engine

PSTerminalUI uses an immediate-mode, double-buffered cell rendering engine designed to minimize terminal I/O and eliminate flicker.

## Frame Lifecycle

On every call to `RenderOnce()` / `PsterminalUiTerminal.Draw()`:

1. **Autoresize Check**: Queries `Backend.GetSize()`. In `Fullscreen` or `Inline` viewport modes, changes to terminal width or height resize internal buffers cleanly and clear invalid trailing areas safely.
2. **Frame Allocation**: Constructs a `PsterminalUiFrame` exposing `$frame.Area`, `$frame.Buffer`, `$frame.Theme`, `$frame.Capabilities`, and `$frame.SetCursorPosition($x, $y)`.
3. **Widget Pass**: Your `View` scriptblock draws widgets into the current `PsterminalUiBuffer`.
4. **Diff Comparison (`Buffer.Diff`)**: Compares the current buffer against the previous frame cell-by-cell (`EqualsCell`), accounting for case sensitivity (`-cne`), multi-column CJK/emoji overwrite cleanup, and VS16 uncertain-width trailing resets.
5. **Batched ANSI Output**: `PsterminalUiAnsiProtocol.RenderDiffBatch` emits minimal cursor moves (skipping CSI cup moves when advancing contiguously along the same row), coalescing unchanged SGR foreground/background/modifier state across adjacent cells, and writing a single buffered write call.
6. **Cursor Placement & Buffer Swap**: Positions the cursor if `SetCursorPosition` was called during the frame (otherwise hides cursor cleanly), flushes output, swaps buffers (`CurrentIndex = 1 - CurrentIndex`), and increments `FrameCount`.

## Zero-Work Idle Frames

When consecutive frames render identical content and styles, `Buffer.Diff` returns zero updates and `RenderDiffBatch` performs zero terminal writes.

- See also: [Buffers and Frames](/guide/buffers-and-frames) · [Terminal Backends](/guide/terminal-backends)
