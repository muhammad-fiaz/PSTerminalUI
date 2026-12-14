---
title: Themes
description: Semantic PsterminalUiTheme tokens, built-in Default/Dark/Light/HighContrast presets, and runtime theme switching.
keywords:
  - PsterminalUiTheme
  - New-PSTerminalUITheme
  - PowerShell TUI dark mode
  - custom semantic themes
---

# Themes

Themes collect semantic UI styles (`Base`, `Surface`, `SurfaceAlt`, `Border`, `BorderFocused`, `Title`, `Text`, `TextMuted`, `Primary`, `Secondary`, `Accent`, `Selection`, `Info`, `Success`, `Warning`, `Error`, `Input`, `InputFocused`, `Button`, `ButtonFocused`, `Header`, `Footer`, `Tooltip`) into a reusable object accessible via `$frame.Theme`.

## Built-In Presets

Retrieve built-in themes via `Get-PSTerminalUITheme`:

```powershell
$dark = Get-PSTerminalUITheme -Name Dark
$light = Get-PSTerminalUITheme -Name Light
$hc = Get-PSTerminalUITheme -Name HighContrast
```

## Creating & Switching Custom Themes

```powershell
$ocean = New-PSTerminalUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{
    Base          = (New-PSTerminalUIStyle -Foreground '#E0F2FE' -Background '#082F49')
    BorderFocused = (New-PSTerminalUIStyle -Foreground '#22D3EE' -Bold)
    Primary       = (New-PSTerminalUIStyle -Foreground '#38BDF8' -Bold)
} -Register

Set-PSTerminalUITheme -Theme $ocean
```

- Next: [Input Handling](/guide/input)
