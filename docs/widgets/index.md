---
title: Widgets Overview
description: Modular widget system in PSTerminalUI spanning basic chrome, layout containers, interactive inputs, telemetry charts, overlays, and scrollable navigation.
keywords:
  - PSTerminalUI widgets catalog
  - PowerShell TUI components
  - PsterminalUiWidget contract
  - composable terminal widgets
---

# Widgets Overview

Every visual element in PSTerminalUI renders cleanly inside a bounded `PsterminalUiRect` via a shared contract (`Render($area, $buffer)`), allowing seamless nesting and composition without exposing low-level buffer indexing or escape codes.

## Widget Categories

- **[Basic Widgets](/widgets/basic)**: `Block`, `TextWidget`, `Paragraph`, `Spacer`, `Separator`, `Clear`
- **[Layout Widgets](/widgets/layout)**: `Container`, `Panel`, `Row`, `Column`, `Grid`, `Flex`, `Stack`
- **[Interactive Widgets](/widgets/interactive)**: `Button`, `TextInput`, `TextArea`, `Checkbox`, `Radio`, `Select`, `Dropdown`, `List`, `Table`, `Tabs`, `Menu`
- **[Display & Chart Widgets](/widgets/display)**: `ProgressBar`, `Gauge`, `Sparkline`, `BarChart`, `Chart`, `Spinner`, `Status`, `Badge`, `Breadcrumb`
- **[Overlay Widgets](/widgets/overlay)**: `Popup`, `Modal`, `Dialog`, `Tooltip`, `Notification`
- **[Navigation & Scroll](/widgets/navigation)**: `Scrollbar`, `Viewport`

## Custom Widgets

Implement any `[PsterminalUiWidget]` subclass or PowerShell object providing a `Render($area, $buffer)` method cleanly (fragment for use inside a `-View` callback):

```powershell
$custom = [PSCustomObject]@{ Text = 'Custom Widget' }
$custom | Add-Member -MemberType ScriptMethod -Name Render -Value {
    param($area, $buffer)
    $null = $buffer.SetStringN($area.X, $area.Y, $this.Text, $area.Width, (New-PSTerminalUIStyle -Bold))
}
$frame.RenderWidget($custom, $frame.Area)
```
