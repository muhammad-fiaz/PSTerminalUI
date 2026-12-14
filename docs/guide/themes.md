---
title: Themes
description: Semantic PstuiTheme tokens, built-in Default/Dark/Light/HighContrast presets, and runtime theme switching.
keywords:
  - PstuiTheme
  - New-PSTUITheme
  - PowerShell TUI dark mode
  - custom semantic themes
---

# Themes

Themes collect semantic UI styles (`Base`, `Surface`, `SurfaceAlt`, `Border`, `BorderFocused`, `Title`, `Text`, `TextMuted`, `Primary`, `Secondary`, `Accent`, `Selection`, `Info`, `Success`, `Warning`, `Error`, `Input`, `InputFocused`, `Button`, `ButtonFocused`, `Header`, `Footer`, `Tooltip`) into a reusable object accessible via `$frame.Theme`.

## Built-In Presets

Retrieve built-in themes via `Get-PSTUITheme`:

```powershell
$dark = Get-PSTUITheme -Name Dark
$light = Get-PSTUITheme -Name Light
$hc = Get-PSTUITheme -Name HighContrast
```

## Creating & Switching Custom Themes

```powershell
$ocean = New-PSTUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{
    Base          = (New-PSTUIStyle -Foreground '#E0F2FE' -Background '#082F49')
    BorderFocused = (New-PSTUIStyle -Foreground '#22D3EE' -Bold)
    Primary       = (New-PSTUIStyle -Foreground '#38BDF8' -Bold)
} -Register

Set-PSTUITheme -Theme $ocean
```

- Next: [Input Handling](/guide/input)
