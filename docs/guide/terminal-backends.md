---
title: Terminal Backends
description: Cross-platform PstuiBackend abstraction, PstuiConsoleBackend console state isolation, and headless PstuiTestBackend testing.
keywords:
  - terminal backend PowerShell
  - PstuiConsoleBackend
  - PstuiTestBackend
  - alternate screen restoration
---

# Terminal Backends

Widgets and layouts in PSTUI never interact with `System.Console` or raw escape sequences directly. All device I/O goes through implementations of `PstuiBackend`.

## Built-In Backends

### `PstuiConsoleBackend`

The production cross-platform console driver:

- Checks interactive TTY validity via `[System.Console]::IsInputRedirected` and `[System.Console]::IsOutputRedirected`.
- Queries capabilities (`Get-PSTUICapability`) before configuring UTF-8 output encoding (`[System.Text.Encoding]::UTF8`), synchronized output (`DEC ?2026`), alternate screen (`?1049h/l`), optional SGR mouse (`?1000;1002;1006h`), and bracketed paste (`?2004h`).
- Restores original console output encoding, `TreatControlCAsInput`, cursor visibility, SGR attributes, and primary screen inside `Restore()`.

### `PstuiTestBackend`

An in-memory deterministic backend created via `New-PSTUITestBackend`:

```powershell
$backend = New-PSTUITestBackend -Width 80 -Height 24
$backend.EnqueueEvent((New-PSTUIKeyEvent -Character 'q'))
$backend.Resize(40, 12)
Export-PSTUIBufferText -Source $backend
```

Inspect `$backend.DrawCalls`, `$backend.TotalUpdatedCells`, `$backend.CursorPos`, `$backend.RecordedAnsi`, and `$backend.Buffer`.

- Next: [Buffers and Frames](/guide/buffers-and-frames)
