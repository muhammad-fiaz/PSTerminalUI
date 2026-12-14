---
title: Public API Reference
description: Complete index of all 70 exported PowerShell cmdlets and public Pstui* classes/enums in PSTUI.
keywords:
  - PSTUI API reference
  - Verb-PSTUI cmdlets
  - Pstui classes enums
  - PowerShell TUI module reference
---

# Public API Reference

PSTUI exports **70 Verb-Noun public functions** via `PSTUI.psd1` alongside **public `Pstui*` classes and enums** via `src/Core/TypeRegistry.ps1`. Every exported function provides complete comment-based help accessible via `Get-Help <CommandName> -Full`.

## API Categories

- **[Application & Capabilities](/api/application)** - `New-PSTUIApplication`, `Start-PSTUIApplication`, `Stop-PSTUIApplication`, `Invoke-PSTUIRender`, `Get-PSTUICapability`, `Test-PSTUICapability`, `Get-PSTUIDiagnostic`, `Clear-PSTUIDiagnostic`
- **[Styling & Themes](/api/styling)** - `New-PSTUIColor`, `New-PSTUIStyle`, `New-PSTUITheme`, `Get-PSTUITheme`, `Set-PSTUITheme`
- **[Layout & Geometry](/api/layout)** - `New-PSTUIRect`, `New-PSTUIPadding`, `New-PSTUIMargin`, `New-PSTUIConstraint`, `New-PSTUILayout`, `Split-PSTUILayout`
- **[Text & Unicode](/api/text)** - `New-PSTUISpan`, `New-PSTUILine`, `New-PSTUIText`, `Get-PSTUIStringWidth`, `ConvertFrom-PSTUIAnsi`
- **[Widget Constructors](/api/widgets)** - Constructors for all Basic, Layout, Interactive, Display, Overlay, and Navigation widgets
- **[Testing & Buffers](/api/testing)** - `New-PSTUITestBackend`, `New-PSTUIBuffer`, `New-PSTUIKeyEvent`, `New-PSTUIMouseEvent`, `New-PSTUIFocusManager`, `Export-PSTUIBufferText`
- **[Public Types & Enums](/api/types)** - Summary of exported `Pstui*` classes and enumerations
