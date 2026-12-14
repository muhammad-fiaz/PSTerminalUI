---
title: Architecture Overview
description: Modular subsystem layout, strict separation of concerns, and PowerShell TypeRegistry loading model in PSTUI.
keywords:
  - PSTUI architecture
  - PowerShell modular framework
  - rendering boundary terminal backend
  - TypeRegistry TypeAccelerators
---

# Architecture Overview

PSTUI organizes every capability under `src/` with strict dependency boundaries so UI widgets never emit raw escape codes directly and platform console differences stay isolated behind the backend interface.

## Module Subsystems

| Directory | Responsibility |
| --- | --- |
| `src/Core/` | Enumerations (`Enums.ps1`), geometry (`PstuiRect`, `PstuiMargin`, `PstuiPadding`), diagnostics queue, OS/terminal capability detection, and `TypeRegistry.ps1` |
| `src/Styling/` | Color conversion & capability downgrading (`PstuiColor`), additive/subtractive `PstuiStyle`, border/bar/spinner glyphs (`PstuiSymbols`), and theme catalog (`PstuiTheme`) |
| `src/Text/` | Unicode grapheme column-width engine (`PstuiUnicode`), `PstuiSpan`, `PstuiLine`, `PstuiText`, SGR ANSI parser, and word-wrapping reflow |
| `src/Rendering/` | Cell structures (`PstuiCell`), double-buffered cell matrix & diff solver (`PstuiBuffer`), and immediate frame abstraction (`PstuiFrame`) |
| `src/Layout/` | Constraint primitives (`PstuiConstraint`), gaps/overlaps (`PstuiSpacing`), priority solver (`PstuiLayout`), and bounded solution cache |
| `src/Input/` | Event types, ANSI/VT + SGR mouse parser (`PstuiVtInputParser`), non-blocking console reader (`PstuiInputReader`), and focus rings (`PstuiFocusManager`) |
| `src/Terminal/` | Batched ANSI encoder (`PstuiAnsiProtocol`), `PstuiBackend` base + `PstuiTerminal`, live `PstuiConsoleBackend`, and headless `PstuiTestBackend` |
| `src/Application/` | Stateful widget state objects (`State.ps1`), shortcut bindings (`PstuiKeyMap`), and lifecycle runner (`PstuiApplication`) |
| `src/Widgets/` | Independent widgets split across `Basic/`, `Layout/`, `Interactive/`, `Display/`, `Overlay/`, and `Navigation/` |
| `src/Public/` | Approved `Verb-Noun` (`*-PSTUI*`) public cmdlets exported through `PSTUI.psd1` |

## Clean Public Class Exposure (`TypeRegistry`)

In PowerShell 7 modules, dot-sourced classes normally stay hidden from caller sessions unless loaded with `using module`. During module initialization, `src/Core/TypeRegistry.ps1` registers all public `Pstui*` classes and enums into PowerShell's session `TypeAccelerators` table and cleanly unregisters them on `Remove-Module PSTUI` (`OnRemove`). Developers can immediately write `Import-Module PSTUI` and access `[PstuiKeyEvent]`, `[PstuiConstraint]`, `[PstuiRect]`, and `[PstuiStatusLevel]` directly in ordinary scripts.

- Continue to [Application Lifecycle](/guide/application-lifecycle)
