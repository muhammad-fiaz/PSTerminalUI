---
title: Styling & Themes API
description: Cmdlet reference for New-PSTUIColor, New-PSTUIStyle, New-PSTUITheme, Get-PSTUITheme, and Set-PSTUITheme.
keywords:
  - New-PSTUIColor New-PSTUIStyle
  - New-PSTUITheme Get-PSTUITheme Set-PSTUITheme
  - PSTUI styling cmdlets
---

# Styling & Themes API

## `New-PSTUIColor`

Constructs a `PstuiColor` via named colors, 256-indexed slot, 24-bit RGB channels, or hex/rgb strings:

- `-Name <String>` (`Cyan`, `LightYellow`, `#38BDF8`, `'rgb(16, 185, 129)'`)
- `-R <Byte> -G <Byte> -B <Byte>`
- `-Index <Byte>` (`0..255`)
- `-Hex <String>` (`#RGB` or `#RRGGBB`)

## `New-PSTUIStyle`

Creates an immutable `PstuiStyle` descriptor:

- `-Foreground <Object>`, `-Background <Object>`, `-UnderlineColor <Object>`
- `-Bold`, `-Dim`, `-Italic`, `-Underlined`, `-Reversed`, `-CrossedOut`
- `-Modifier <PstuiModifier>`, `-RemoveModifier <PstuiModifier>`, `-Reset`

## `New-PSTUITheme`, `Get-PSTUITheme`, `Set-PSTUITheme`

- `New-PSTUITheme -Name <String> [-BasePreset <Default|Dark|Light|HighContrast>] [-Tokens <Hashtable>] [-Register]`
- `Get-PSTUITheme [[-Name] <String>] [-ListAvailable]`
- `Set-PSTUITheme [-Theme] <Object>` - Sets the default theme returned cleanly for new applications.
