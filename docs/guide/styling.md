---
title: Styling & Colors
description: Creating RGB hex, 256-indexed, and named terminal colors alongside incremental PstuiStyle modifiers.
keywords:
  - PstuiColor
  - PstuiStyle
  - PowerShell terminal colors
  - SGR text modifiers
---

# Styling & Colors

## Colors (`New-PSTUIColor`)

PSTUI represents terminal colors at three fidelity levels and automatically downsamples when emitting SGR codes according to detected terminal capabilities:

- **Named 16**: `'Black'`, `'Red'`, `'Green'`, `'Yellow'`, `'Blue'`, `'Magenta'`, `'Cyan'`, `'Gray'`, `'DarkGray'`, `'LightRed'`, `'LightGreen'`, `'LightYellow'`, `'LightBlue'`, `'LightMagenta'`, `'LightCyan'`, `'White'`, `'Reset'`
- **256 Indexed**: `New-PSTUIColor -Index 196` (`0..255`)
- **24-bit TrueColor**: `New-PSTUIColor -Hex '#38BDF8'` (`#RGB`, `#RRGGBB`, `'rgb(r,g,b)'`, or `-R -G -B`)

## Incremental Styling (`New-PSTUIStyle`)

Styles support **additive** (`Bold`, `Dim`, `Italic`, `Underlined`, `Reversed`, `CrossedOut`) and **subtractive** (`-RemoveModifier`) composition via `$baseStyle.Patch($overrideStyle)`:

```powershell
$base = New-PSTUIStyle -Foreground Cyan -Background '#0F172A' -Bold
$child = $base.Patch((New-PSTUIStyle -Foreground Yellow -Italic -RemoveModifier Bold))
```

- Next: [Themes](/guide/themes)
