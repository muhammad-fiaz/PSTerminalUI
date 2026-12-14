---
title: Styling & Themes API
description: Cmdlet reference for New-PSTerminalUIColor, New-PSTerminalUIStyle, New-PSTerminalUITheme, Get-PSTerminalUITheme, and Set-PSTerminalUITheme.
keywords:
  - New-PSTerminalUIColor New-PSTerminalUIStyle
  - New-PSTerminalUITheme Get-PSTerminalUITheme Set-PSTerminalUITheme
  - PSTerminalUI styling cmdlets
---

# Styling & Themes API

## `New-PSTerminalUIColor`

Constructs a `PsterminalUiColor` via named colors, 256-indexed slot, 24-bit RGB channels, or hex/rgb strings:

- `-Name <String>` (`Cyan`, `LightYellow`, `#38BDF8`, `'rgb(16, 185, 129)'`)
- `-R <Byte> -G <Byte> -B <Byte>`
- `-Index <Byte>` (`0..255`)
- `-Hex <String>` (`#RGB` or `#RRGGBB`)

## `New-PSTerminalUIStyle`

Creates an immutable `PsterminalUiStyle` descriptor:

- `-Foreground <Object>`, `-Background <Object>`, `-UnderlineColor <Object>`
- `-Bold`, `-Dim`, `-Italic`, `-Underlined`, `-Reversed`, `-CrossedOut`
- `-Modifier <PsterminalUiModifier>`, `-RemoveModifier <PsterminalUiModifier>`, `-Reset`

## `New-PSTerminalUITheme`, `Get-PSTerminalUITheme`, `Set-PSTerminalUITheme`

- `New-PSTerminalUITheme -Name <String> [-BasePreset <Default|Dark|Light|HighContrast>] [-Tokens <Hashtable>] [-Register]`
- `Get-PSTerminalUITheme [[-Name] <String>] [-ListAvailable]`
- `Set-PSTerminalUITheme [-Theme] <Object>` - Sets the default theme returned cleanly for new applications.
