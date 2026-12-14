---
title: Application & Capabilities API
description: Reference for New-PSTerminalUIApplication, Start-PSTerminalUIApplication, Stop-PSTerminalUIApplication, Invoke-PSTerminalUIRender, and capability/diagnostic cmdlets.
keywords:
  - New-PSTerminalUIApplication
  - Start-PSTerminalUIApplication Stop-PSTerminalUIApplication
  - Invoke-PSTerminalUIRender
  - Get-PSTerminalUICapability Test-PSTerminalUICapability
---

# Application & Capabilities API

## `New-PSTerminalUIApplication`

Constructs an independent `PsterminalUiApplication` instance.

**Parameters**: `-Title <String>`, `-State <Object>`, `-View <ScriptBlock>`, `-Update <ScriptBlock>`, `-OnEvent <ScriptBlock>`, `-OnStart <ScriptBlock>`, `-OnStop <ScriptBlock>`, `-Backend <PsterminalUiBackend>`, `-Theme <PsterminalUiTheme>`, `-ViewportMode <PsterminalUiViewportMode>`, `-InlineHeight <Int32>`, `-FixedArea <PsterminalUiRect>`, `-TickRateMs <Int32>`, `-MaxFrames <Int32>`, `-EnableMouse`, `-DisableAlternateScreen`.

## `Start-PSTerminalUIApplication` / `Stop-PSTerminalUIApplication`

- `Start-PSTerminalUIApplication [-Application] <PsterminalUiApplication>` - Initializes backend, executes main event/render loop, and guarantees `Restore()` on shutdown or exception.
- `Stop-PSTerminalUIApplication [-Application] <PsterminalUiApplication>` - Signals the application loop cleanly to terminate after the active iteration.

## `Invoke-PSTerminalUIRender`

Renders a widget into an active `PsterminalUiFrame` or `PsterminalUiBuffer`:

- `Invoke-PSTerminalUIRender -Frame <PsterminalUiFrame> -Widget <Object> [-Area <PsterminalUiRect>] [-State <Object>]`
- `Invoke-PSTerminalUIRender -Buffer <PsterminalUiBuffer> -Widget <Object> [-Area <PsterminalUiRect>] [-State <Object>]`

## Capability & Diagnostic Cmdlets

- `Get-PSTerminalUICapability [-Environment <Hashtable>]` -> `PsterminalUiTerminalCapabilities`
- `Test-PSTerminalUICapability [-Capability] <String> [-Environment <Hashtable>]` -> `Boolean` (`AnsiVt`, `TrueColor`, `Color256`, `Color`, `Unicode`, `Mouse`, `AlternateScreen`, `BracketedPaste`, `SynchronizedOutput`, `Interactive`)
- `Get-PSTerminalUIDiagnostic [-Level <PsterminalUiDiagnosticLevel>]` -> Diagnostic records
- `Clear-PSTerminalUIDiagnostic` -> Clears stored diagnostic log queue
