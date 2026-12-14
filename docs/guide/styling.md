---
title: Styling & Colors
description: Creating RGB hex, 256-indexed, and named terminal colors alongside incremental PsterminalUiStyle modifiers.
keywords:
  - PsterminalUiColor
  - PsterminalUiStyle
  - PowerShell terminal colors
  - SGR text modifiers
---

# Styling & Colors

## Colors (`New-PSTerminalUIColor`)

PSTerminalUI represents terminal colors at three fidelity levels and automatically downsamples when emitting SGR codes according to detected terminal capabilities:

- **Named 16**: `'Black'`, `'Red'`, `'Green'`, `'Yellow'`, `'Blue'`, `'Magenta'`, `'Cyan'`, `'Gray'`, `'DarkGray'`, `'LightRed'`, `'LightGreen'`, `'LightYellow'`, `'LightBlue'`, `'LightMagenta'`, `'LightCyan'`, `'White'`, `'Reset'`
- **256 Indexed**: `New-PSTerminalUIColor -Index 196` (`0..255`)
- **24-bit TrueColor**: `New-PSTerminalUIColor -Hex '#38BDF8'` (`#RGB`, `#RRGGBB`, `'rgb(r,g,b)'`, or `-R -G -B`)

## Incremental Styling (`New-PSTerminalUIStyle`)

Styles support **additive** (`Bold`, `Dim`, `Italic`, `Underlined`, `Reversed`, `CrossedOut`) and **subtractive** (`-RemoveModifier`) composition via `$baseStyle.Patch($overrideStyle)`:

```powershell
$base = New-PSTerminalUIStyle -Foreground Cyan -Background '#0F172A' -Bold
$child = $base.Patch((New-PSTerminalUIStyle -Foreground Yellow -Italic -RemoveModifier Bold))
```

- Next: [Themes](/guide/themes)
