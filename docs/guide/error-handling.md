---
title: Error Handling & Cleanup
description: Exception-safe terminal restoration, strict mode safety, and diagnostic logging via Get-PSTerminalUIDiagnostic.
keywords:
  - PowerShell terminal cleanup
  - PsterminalUiBackend Restore
  - Get-PSTerminalUIDiagnostic
  - exception safe TUI
---

# Error Handling & Cleanup

Leaving a user's terminal stuck in alternate-screen mode, hidden cursor state, or mouse-capture mode after a crash degrades the shell experience. PSTerminalUI guards terminal restoration across three layers:

1. **Try / Finally Application Loop**: `PsterminalUiApplication.Run()` wraps event handling and rendering in `try { ... } finally { $this.Backend.Restore() }` so exceptions unwind and restore terminal state immediately.
2. **PowerShell Engine Exit Subscription**: Registers a `PsEngineEvent.Exiting` handler during active runs to invoke `Restore()` cleanly on host termination.
3. **Module `OnRemove` Hook**: Tracks active initialized backends in `$script:PSTerminalUIActiveBackends` and calls `Restore()` cleanly when `Remove-Module PSTerminalUI` executes.

## Internal Diagnostics

```powershell
Get-PSTerminalUIDiagnostic
Get-PSTerminalUIDiagnostic -Level Warning
Clear-PSTerminalUIDiagnostic
```
