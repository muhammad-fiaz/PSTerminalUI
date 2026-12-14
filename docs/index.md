---
layout: home
title: Native PowerShell Terminal UI Framework
titleTemplate: PSTerminalUI - :title
description: Build beautiful, interactive terminal applications natively in PowerShell across Windows, Linux, and macOS with responsive layouts, modular widgets, and differential rendering.
keywords:
  - PSTerminalUI
  - PowerShell TUI framework
  - PowerShell terminal UI
  - cross-platform terminal widgets
  - PowerShell 7 dashboard
hero:
  name: PSTerminalUI
  text: Terminal UI Framework for PowerShell
  tagline: Build beautiful, interactive terminal applications cleanly in pure native PowerShell across Windows, Linux, and macOS.
  image:
    src: /logo.svg
    alt: PSTerminalUI Logo
  actions:
    - theme: brand
      text: Quick Start
      link: /guide/quick-start
    - theme: alt
      text: Widgets Catalog
      link: /widgets/
    - theme: alt
      text: API Reference
      link: /api/
    - theme: alt
      text: Tutorials
      link: /examples/
features:
  - icon: 🧩
    title: 29+ Modular Widgets
    details: Build forms, dashboards, scrollable tables, menus, gauges, Braille charts, and modal dialogs using idiomatic Verb-PSTerminalUI* commands.
  - icon: 📐
    title: Constraint Layout Engine
    details: Split areas dynamically with Length, Percentage, Ratio, Min, Max, and Fill constraints plus Flex distribution and margins.
  - icon: ⚡
    title: Differential Cell Rendering
    details: Compare off-screen cell buffers between frames cleanly and emit batched SGR and cursor-optimized ANSI output.
  - icon: 🌐
    title: Cross-Platform PowerShell 7.4+
    details: Runs natively on Windows, Linux, and macOS .NET consoles with zero native executables or runtime module dependencies.
  - icon: 🎨
    title: TrueColor & Custom Themes
    details: Supports 24-bit RGB hex, 256-color indexed, and 16-color named palettes with semantic Dark, Light, HighContrast, and custom themes.
  - icon: 🧪
    title: Deterministic TestBackend
    details: Test layouts, Unicode width edge cases, focus transitions, and exception cleanup deterministically without a live interactive TTY.
---

## Quick Runnable Example

Save the script below as `hello-psterminalui.ps1` after importing the PSTerminalUI module and run it with `pwsh -NoProfile -File .\hello-psterminalui.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$app = New-PSTerminalUIApplication -Title 'Hello PSTerminalUI' -Update {
    param($state, $event, $application)
    # Returning 'Quit' exits the loop cleanly and restores terminal state.
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $block = New-PSTerminalUIBlock -Title ' PSTerminalUI ' -BottomTitle ' q / Esc: Exit ' -BorderType Rounded -TitleAlignment Center
    $body = New-PSTerminalUIParagraph -Text "Hello from PSTerminalUI!`nViewport: $($frame.Area.Width)x$($frame.Area.Height)" -Alignment Center -Wrap -Block $block
    $frame.RenderWidget($body, $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
```

Illustrative terminal output on a 46x7 viewport:

```text
╭────────────────── PSTerminalUI ───────────────────╮
│                                            │
│              Hello from PSTerminalUI!             │
│              Viewport: 46x7                │
│                                            │
│                                            │
╰────────────── q / Esc: Exit ───────────────╯
```
