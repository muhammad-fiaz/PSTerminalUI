---
title: Terminal Backends
description: Cross-platform PsterminalUiBackend abstraction, PsterminalUiConsoleBackend console state isolation, and headless PsterminalUiTestBackend testing.
keywords:
  - terminal backend PowerShell
  - PsterminalUiConsoleBackend
  - PsterminalUiTestBackend
  - alternate screen restoration
---

# Terminal Backends

Widgets and layouts in PSTerminalUI never interact with `System.Console` or raw escape sequences directly. All device I/O goes through implementations of `PsterminalUiBackend`.

## Built-In Backends

### `PsterminalUiConsoleBackend`

The production cross-platform console driver:

- Checks interactive TTY validity via `[System.Console]::IsInputRedirected` and `[System.Console]::IsOutputRedirected`.
- Queries capabilities (`Get-PSTerminalUICapability`) before configuring UTF-8 output encoding (`[System.Text.Encoding]::UTF8`), synchronized output (`DEC ?2026`), alternate screen (`?1049h/l`), optional SGR mouse (`?1000;1002;1006h`), and bracketed paste (`?2004h`).
- Restores original console output encoding, `TreatControlCAsInput`, cursor visibility, SGR attributes, and primary screen inside `Restore()`.

### `PsterminalUiTestBackend`

An in-memory deterministic backend created via `New-PSTerminalUITestBackend`:

```powershell
$backend = New-PSTerminalUITestBackend -Width 80 -Height 24
$backend.EnqueueEvent((New-PSTerminalUIKeyEvent -Character 'q'))
$backend.Resize(40, 12)
Export-PSTerminalUIBufferText -Source $backend
```

Inspect `$backend.DrawCalls`, `$backend.TotalUpdatedCells`, `$backend.CursorPos`, `$backend.RecordedAnsi`, and `$backend.Buffer`.

- Next: [Buffers and Frames](/guide/buffers-and-frames)
