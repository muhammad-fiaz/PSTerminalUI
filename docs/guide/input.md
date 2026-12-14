---
title: Input Handling
description: Cross-platform event model (Key, Mouse, Paste, Resize, Tick) and non-blocking console reader pipeline.
keywords:
  - PSTerminalUI input handling
  - PsterminalUiEvent
  - PsterminalUiVtInputParser
  - terminal event routing
---

# Input Handling

PSTerminalUI normalizes raw console keys and ANSI/VT sequences across platforms into strongly typed event classes:

- `PsterminalUiKeyEvent` - Logical `Key` enum, `Character`, and `Modifiers` (`Shift`, `Alt`, `Control`)
- `PsterminalUiMouseEvent` - `Action` (`Down`, `Up`, `Drag`, `Move`, `ScrollUp`, `ScrollDown`, etc.), `Button`, and 0-based `X`, `Y`
- `PsterminalUiPasteEvent` - Decoded bracketed paste payload (`Text`)
- `PsterminalUiResizeEvent` - Terminal viewport dimensions (`Width`, `Height`)
- `PsterminalUiTickEvent` - Periodic timer notifications carrying `Frame` index and elapsed `DeltaSeconds`

## Event Dispatch Pipeline

When an event arrives in `Start-PSTerminalUIApplication`:

1. **Ctrl+C Check**: If `QuitOnCtrlC` is enabled and `Ctrl+C` arrives, stops gracefully.
2. **Application `-Update`**: Runs user state reducer (`return 'Quit'` stops immediately).
3. **`-OnEvent` Hook**: Runs secondary event observer unless `$event.Handled` was set.
4. **`$application.KeyMap`**: Invokes matching shortcut bindings (`Bind('Ctrl+S', ...)`).
5. **`$application.Focus`**: Intercepts `Tab` and `Shift+Tab` (`BackTab`) to cycle widget focus automatically.

- Next: [Keyboard Events](/guide/keyboard) · [Mouse Events](/guide/mouse) · [Focus Management](/guide/focus)
