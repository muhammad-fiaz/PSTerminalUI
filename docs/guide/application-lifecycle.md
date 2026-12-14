---
title: Application Lifecycle
description: How PSTerminalUI initializes backends, executes Model-Update-View event loops, handles Ctrl+C, and restores terminal state safely.
keywords:
  - PSTerminalUI application lifecycle
  - PsterminalUiApplication Run
  - terminal restoration PowerShell
  - OnStart OnStop hooks
---

# Application Lifecycle

`PsterminalUiApplication` (created via `New-PSTerminalUIApplication` and executed via `Start-PSTerminalUIApplication`) manages initialization, input/tick loop scheduling, error recovery, and guaranteed terminal cleanup.

## Execution Sequence

1. **Initialization**: Resolves `PsterminalUiConsoleBackend` (unless a custom backend such as `PsterminalUiTestBackend` was supplied), enables optional alternate screen, SGR mouse tracking, and bracketed paste, hides the cursor, and sets window title.
2. **Engine Event Hook**: Registers an internal `Exiting` engine event subscription to guarantee `Backend.Restore()` runs even if the PowerShell host exits abnormally.
3. **`OnStart` Callback**: Invoked once inside `try` before the first frame-ideal for configuring focus rings (`$app.Focus.SetFocusOrder(...)`) and global keybindings (`$app.KeyMap.Bind(...)`).
4. **Main Loop (`while ($this.IsRunning)`)**:
   - Calls `RenderOnce()` -> `PsterminalUiTerminal.Draw(...)` to lay out and render widgets + active `Notifications`.
   - Checks `MaxFrames` limit if configured for bounded headless runs.
   - Polls events (`Backend.PollEvent($TickRateMs)`), draining up to 16 burst events per frame or emitting `PsterminalUiTickEvent` when the tick interval elapses.
5. **Shutdown (`finally`)**: Invokes `OnStop`, unregisters the engine exit subscription, and calls `Backend.Restore()` unconditionally to restore normal screen, original console encodings, and visible cursor.

## Stopping an Application

- Return `'Quit'` from the `-Update` scriptblock, or
- Call `$application.Stop()` / `Stop-PSTerminalUIApplication -Application $application`, or
- Press `Ctrl+C` while `QuitOnCtrlC` is `$true` (enabled by default).

- Next: [Rendering Engine](/guide/rendering)
