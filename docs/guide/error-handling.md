---
title: Error Handling & Cleanup
description: Exception-safe terminal restoration, strict mode safety, and diagnostic logging via Get-PSTUIDiagnostic.
keywords:
  - PowerShell terminal cleanup
  - PstuiBackend Restore
  - Get-PSTUIDiagnostic
  - exception safe TUI
---

# Error Handling & Cleanup

Leaving a user's terminal stuck in alternate-screen mode, hidden cursor state, or mouse-capture mode after a crash degrades the shell experience. PSTUI guards terminal restoration across three layers:

1. **Try / Finally Application Loop**: `PstuiApplication.Run()` wraps event handling and rendering in `try { ... } finally { $this.Backend.Restore() }` so exceptions unwind and restore terminal state immediately.
2. **PowerShell Engine Exit Subscription**: Registers a `PsEngineEvent.Exiting` handler during active runs to invoke `Restore()` cleanly on host termination.
3. **Module `OnRemove` Hook**: Tracks active initialized backends in `$script:PSTUIActiveBackends` and calls `Restore()` cleanly when `Remove-Module PSTUI` executes.

## Internal Diagnostics

```powershell
Get-PSTUIDiagnostic
Get-PSTUIDiagnostic -Level Warning
Clear-PSTUIDiagnostic
```
