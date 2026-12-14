---
title: Application & Capabilities API
description: Reference for New-PSTUIApplication, Start-PSTUIApplication, Stop-PSTUIApplication, Invoke-PSTUIRender, and capability/diagnostic cmdlets.
keywords:
  - New-PSTUIApplication
  - Start-PSTUIApplication Stop-PSTUIApplication
  - Invoke-PSTUIRender
  - Get-PSTUICapability Test-PSTUICapability
---

# Application & Capabilities API

## `New-PSTUIApplication`

Constructs an independent `PstuiApplication` instance.

**Parameters**: `-Title <String>`, `-State <Object>`, `-View <ScriptBlock>`, `-Update <ScriptBlock>`, `-OnEvent <ScriptBlock>`, `-OnStart <ScriptBlock>`, `-OnStop <ScriptBlock>`, `-Backend <PstuiBackend>`, `-Theme <PstuiTheme>`, `-ViewportMode <PstuiViewportMode>`, `-InlineHeight <Int32>`, `-FixedArea <PstuiRect>`, `-TickRateMs <Int32>`, `-MaxFrames <Int32>`, `-EnableMouse`, `-DisableAlternateScreen`.

## `Start-PSTUIApplication` / `Stop-PSTUIApplication`

- `Start-PSTUIApplication [-Application] <PstuiApplication>` - Initializes backend, executes main event/render loop, and guarantees `Restore()` on shutdown or exception.
- `Stop-PSTUIApplication [-Application] <PstuiApplication>` - Signals the application loop cleanly to terminate after the active iteration.

## `Invoke-PSTUIRender`

Renders a widget into an active `PstuiFrame` or `PstuiBuffer`:

- `Invoke-PSTUIRender -Frame <PstuiFrame> -Widget <Object> [-Area <PstuiRect>] [-State <Object>]`
- `Invoke-PSTUIRender -Buffer <PstuiBuffer> -Widget <Object> [-Area <PstuiRect>] [-State <Object>]`

## Capability & Diagnostic Cmdlets

- `Get-PSTUICapability [-Environment <Hashtable>]` -> `PstuiTerminalCapabilities`
- `Test-PSTUICapability [-Capability] <String> [-Environment <Hashtable>]` -> `Boolean` (`AnsiVt`, `TrueColor`, `Color256`, `Color`, `Unicode`, `Mouse`, `AlternateScreen`, `BracketedPaste`, `SynchronizedOutput`, `Interactive`)
- `Get-PSTUIDiagnostic [-Level <PstuiDiagnosticLevel>]` -> Diagnostic records
- `Clear-PSTUIDiagnostic` -> Clears stored diagnostic log queue
