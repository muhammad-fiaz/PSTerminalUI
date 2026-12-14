---
title: Architecture Overview
description: Modular subsystem layout, strict separation of concerns, and PowerShell TypeRegistry loading model in PSTerminalUI.
keywords:
  - PSTerminalUI architecture
  - PowerShell modular framework
  - rendering boundary terminal backend
  - TypeRegistry TypeAccelerators
---

# Architecture Overview

PSTerminalUI organizes every capability under `src/` with strict dependency boundaries so UI widgets never emit raw escape codes directly and platform console differences stay isolated behind the backend interface.

## Module Subsystems

| Directory | Responsibility |
| --- | --- |
| `src/Core/` | Enumerations (`Enums.ps1`), geometry (`PsterminalUiRect`, `PsterminalUiMargin`, `PsterminalUiPadding`), diagnostics queue, OS/terminal capability detection, and `TypeRegistry.ps1` |
| `src/Styling/` | Color conversion & capability downgrading (`PsterminalUiColor`), additive/subtractive `PsterminalUiStyle`, border/bar/spinner glyphs (`PsterminalUiSymbols`), and theme catalog (`PsterminalUiTheme`) |
| `src/Text/` | Unicode grapheme column-width engine (`PsterminalUiUnicode`), `PsterminalUiSpan`, `PsterminalUiLine`, `PsterminalUiText`, SGR ANSI parser, and word-wrapping reflow |
| `src/Rendering/` | Cell structures (`PsterminalUiCell`), double-buffered cell matrix & diff solver (`PsterminalUiBuffer`), and immediate frame abstraction (`PsterminalUiFrame`) |
| `src/Layout/` | Constraint primitives (`PsterminalUiConstraint`), gaps/overlaps (`PsterminalUiSpacing`), priority solver (`PsterminalUiLayout`), and bounded solution cache |
| `src/Input/` | Event types, ANSI/VT + SGR mouse parser (`PsterminalUiVtInputParser`), non-blocking console reader (`PsterminalUiInputReader`), and focus rings (`PsterminalUiFocusManager`) |
| `src/Terminal/` | Batched ANSI encoder (`PsterminalUiAnsiProtocol`), `PsterminalUiBackend` base + `PsterminalUiTerminal`, live `PsterminalUiConsoleBackend`, and headless `PsterminalUiTestBackend` |
| `src/Application/` | Stateful widget state objects (`State.ps1`), shortcut bindings (`PsterminalUiKeyMap`), and lifecycle runner (`PsterminalUiApplication`) |
| `src/Widgets/` | Independent widgets split across `Basic/`, `Layout/`, `Interactive/`, `Display/`, `Overlay/`, and `Navigation/` |
| `src/Public/` | Approved `Verb-Noun` (`*-PSTerminalUI*`) public cmdlets exported through `PSTerminalUI.psd1` |

## Clean Public Class Exposure (`TypeRegistry`)

In PowerShell 7 modules, dot-sourced classes normally stay hidden from caller sessions unless loaded with `using module`. During module initialization, `src/Core/TypeRegistry.ps1` registers all public `PsterminalUi*` classes and enums into PowerShell's session `TypeAccelerators` table and cleanly unregisters them on `Remove-Module PSTerminalUI` (`OnRemove`). Developers can immediately write `Import-Module PSTerminalUI` and access `[PsterminalUiKeyEvent]`, `[PsterminalUiConstraint]`, `[PsterminalUiRect]`, and `[PsterminalUiStatusLevel]` directly in ordinary scripts.

- Continue to [Application Lifecycle](/guide/application-lifecycle)
