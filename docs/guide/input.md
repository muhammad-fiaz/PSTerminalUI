---
title: Input Handling
description: Cross-platform event model (Key, Mouse, Paste, Resize, Tick) and non-blocking console reader pipeline.
keywords:
  - PSTUI input handling
  - PstuiEvent
  - PstuiVtInputParser
  - terminal event routing
---

# Input Handling

PSTUI normalizes raw console keys and ANSI/VT sequences across platforms into strongly typed event classes:

- `PstuiKeyEvent` - Logical `Key` enum, `Character`, and `Modifiers` (`Shift`, `Alt`, `Control`)
- `PstuiMouseEvent` - `Action` (`Down`, `Up`, `Drag`, `Move`, `ScrollUp`, `ScrollDown`, etc.), `Button`, and 0-based `X`, `Y`
- `PstuiPasteEvent` - Decoded bracketed paste payload (`Text`)
- `PstuiResizeEvent` - Terminal viewport dimensions (`Width`, `Height`)
- `PstuiTickEvent` - Periodic timer notifications carrying `Frame` index and elapsed `DeltaSeconds`

## Event Dispatch Pipeline

When an event arrives in `Start-PSTUIApplication`:

1. **Ctrl+C Check**: If `QuitOnCtrlC` is enabled and `Ctrl+C` arrives, stops gracefully.
2. **Application `-Update`**: Runs user state reducer (`return 'Quit'` stops immediately).
3. **`-OnEvent` Hook**: Runs secondary event observer unless `$event.Handled` was set.
4. **`$application.KeyMap`**: Invokes matching shortcut bindings (`Bind('Ctrl+S', ...)`).
5. **`$application.Focus`**: Intercepts `Tab` and `Shift+Tab` (`BackTab`) to cycle widget focus automatically.

- Next: [Keyboard Events](/guide/keyboard) · [Mouse Events](/guide/mouse) · [Focus Management](/guide/focus)
