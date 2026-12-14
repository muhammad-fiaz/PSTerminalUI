---
title: Keyboard Events & KeyMap
description: Keyboard codes, CSI/SS3 sequences, modifier detection helpers, and global KeyMap shortcut registration.
keywords:
  - PsterminalUiKeyEvent
  - PsterminalUiKeyMap
  - PowerShell console key handling
  - keyboard shortcuts TUI
---

# Keyboard Events & KeyMap

`PsterminalUiVtInputParser` and `PsterminalUiInputReader` decode `.NET ConsoleKeyInfo` presses, ANSI CSI/SS3 escape sequences (`Up`/`Down`/`Left`/`Right`, `Home`, `End`, `Insert`, `Delete`, `PageUp`, `PageDown`, `F1`–`F12`), xterm modifier bits (`Shift`, `Alt`, `Control`), UTF-16 surrogate pairs, and bracketed paste streams (`ESC[200~ ... ESC[201~`).

## Inspecting Key Events

```powershell
if ($event -is [PsterminalUiKeyEvent]) {
    if ($event.HasCtrl() -and $event.Character -eq 's') {
        # Handle Ctrl+S
    }
    elseif ($event.Key -eq [PsterminalUiKey]::Enter) {
        # Handle Enter
    }
}
```

Helper methods on `PsterminalUiKeyEvent`: `.HasCtrl()`, `.HasAlt()`, `.HasShift()`.

## Global Shortcuts via `PsterminalUiKeyMap`

Bind application-wide shortcuts inside `-OnStart`:

```powershell
$app.KeyMap.Bind('Ctrl+K', 'Clear Logs', {
    param($state, $application)
    $state.Logs.Clear()
})
```
