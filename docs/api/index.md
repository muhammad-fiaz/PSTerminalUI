---
title: Public API Reference
description: Complete index of all 70 exported PowerShell cmdlets and public PsterminalUi* classes/enums in PSTerminalUI.
keywords:
  - PSTerminalUI API reference
  - Verb-PSTerminalUI cmdlets
  - PsterminalUi classes enums
  - PowerShell TUI module reference
---

# Public API Reference

PSTerminalUI exports **70 Verb-Noun public functions** via `PSTerminalUI.psd1` alongside **public `PsterminalUi*` classes and enums** via `src/Core/TypeRegistry.ps1`. Every exported function provides complete comment-based help accessible via `Get-Help <CommandName> -Full`.

## API Categories

- **[Application & Capabilities](/api/application)** - `New-PSTerminalUIApplication`, `Start-PSTerminalUIApplication`, `Stop-PSTerminalUIApplication`, `Invoke-PSTerminalUIRender`, `Get-PSTerminalUICapability`, `Test-PSTerminalUICapability`, `Get-PSTerminalUIDiagnostic`, `Clear-PSTerminalUIDiagnostic`
- **[Styling & Themes](/api/styling)** - `New-PSTerminalUIColor`, `New-PSTerminalUIStyle`, `New-PSTerminalUITheme`, `Get-PSTerminalUITheme`, `Set-PSTerminalUITheme`
- **[Layout & Geometry](/api/layout)** - `New-PSTerminalUIRect`, `New-PSTerminalUIPadding`, `New-PSTerminalUIMargin`, `New-PSTerminalUIConstraint`, `New-PSTerminalUILayout`, `Split-PSTerminalUILayout`
- **[Text & Unicode](/api/text)** - `New-PSTerminalUISpan`, `New-PSTerminalUILine`, `New-PSTerminalUIText`, `Get-PSTerminalUIStringWidth`, `ConvertFrom-PSTerminalUIAnsi`
- **[Widget Constructors](/api/widgets)** - Constructors for all Basic, Layout, Interactive, Display, Overlay, and Navigation widgets
- **[Testing & Buffers](/api/testing)** - `New-PSTerminalUITestBackend`, `New-PSTerminalUIBuffer`, `New-PSTerminalUIKeyEvent`, `New-PSTerminalUIMouseEvent`, `New-PSTerminalUIFocusManager`, `Export-PSTerminalUIBufferText`
- **[Public Types & Enums](/api/types)** - Summary of exported `PsterminalUi*` classes and enumerations
