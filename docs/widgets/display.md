---
title: Display & Chart Widgets
description: Build progress bars, fractional gauges, sparklines, bar charts, Braille X/Y charts, spinners, badges, and breadcrumbs in PowerShell.
keywords:
  - New-PSTUIGauge ProgressBar
  - New-PSTUIChart Braille plotting
  - New-PSTUISparkline BarChart
  - New-PSTUISpinner Status Badge Breadcrumb
---

# Display & Chart Widgets

Display widgets render quantitative telemetry, animated activity indicators, navigation trails, and formatted status badges.

## Complete Telemetry Display Example

Save as `telemetry-charts.ps1` and run via `pwsh -NoProfile -File .\telemetry-charts.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$spinner = New-PSTUISpinner -Label 'Polling synthetic telemetry...' -SpinnerStyle Dots
$barData = @(
    @{ Label = 'Core0'; Value = 42 },
    @{ Label = 'Core1'; Value = 78 },
    @{ Label = 'Core2'; Value = 55 }
)
$chart = New-PSTUIChart -Datasets @(
    @{ Name = 'Signal'; Points = @(@(0, 20), @(25, 65), @(50, 42), @(75, 88), @(100, 61)); GraphType = 'Line'; Marker = 'Braille' }
) -XBounds @(0, 100) -YBounds @(0, 100) -XLabels @('0s', '50s', '100s') -YLabels @('0%', '50%', '100%') -Block (New-PSTUIBlock -Title ' Braille 2x4 Line Plot ')

$state = @{ Spinner = $spinner; Ratio = 0.65 }

$app = New-PSTUIApplication -Title 'Display & Chart Widgets' -TickRateMs 120 -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    if ($ev -is [PstuiTickEvent]) {
        $st.Spinner.Advance()
        $st.Ratio = (($st.Ratio * 100) + 2) % 100 / 100.0
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 1),
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $rows[2] -Constraints @(
        (New-PSTUIConstraint -Percentage 60),
        (New-PSTUIConstraint -Fill 1)
    )

    $frame.RenderWidget($st.Spinner, $rows[0])
    $frame.RenderWidget((New-PSTUIGauge -Ratio $st.Ratio -UseUnicode -Label "$([int]($st.Ratio * 100))%" -Block (New-PSTUIBlock -Title '8-Step Unicode Gauge')), $rows[1])
    $frame.RenderWidget($chart, $cols[0])
    $frame.RenderWidget((New-PSTUIBarChart -Bars $barData -BarWidth 5 -BarGap 2 -Block (New-PSTUIBlock -Title 'Per-Core Bars')), $cols[1])
    $frame.RenderWidget((New-PSTUIBreadcrumb -Segments @('Cluster', 'Metrics', 'Live View') -Separator ' > '), $rows[3])
}

Start-PSTUIApplication -Application $app
```

## Available Components

- **`ProgressBar` (`New-PSTUIProgressBar`)**: Compact labeled progress bar supporting percentage/ratio and `-Ascii` fallback.
- **`Gauge` (`New-PSTUIGauge`)**: Unicode fractional block progress gauge with auto-inverted label contrast.
- **`Sparkline` (`New-PSTUISparkline`)**: 9-level vertical block micro-chart supporting normal and `-RightToLeft` directionality.
- **`BarChart` (`New-PSTUIBarChart`)**: Categorical vertical/horizontal bar plotting.
- **`Chart` (`New-PSTUIChart`)**: High-density Cartesian plotter rendering Braille 2x4 subpixels, `Line` or `Scatter` modes, axes, and dataset legends.
- **`Spinner` (`New-PSTUISpinner`)**: Animated frame spinner (`Dots`, `Line`, `Arc`, `Box`, `Arrow`, `Bounce`, `Ascii`).
- **`Status`, `Badge`, & `Breadcrumb`**: Semantic status bars, pill badges, and breadcrumb paths.
