---
title: System & Process Monitors
description: Build complete terminal system resource dashboards and live OS process monitors in pure PowerShell using Gauges, Sparklines, and Tables.
keywords:
  - PowerShell system monitor TUI
  - PowerShell process monitor table
  - New-PSTerminalUIGauge Sparkline Table
  - PSTerminalUI monitoring tutorial
---

# Building System & Process Monitors

Terminal dashboards excel at pairing real-time PowerShell cmdlet outputs (`Get-Process`, `[Environment]`, `.NET GC`) with structured multi-pane layouts and keyboard refresh controls. This tutorial builds two complete monitoring applications step by step directly in Markdown.

---

## Tutorial 1: System & Runtime Telemetry Dashboard

This script displays live PowerShell process memory inside a Unicode 8-step `Gauge`, host capabilities via `Get-PSTerminalUICapability`, and a rolling synthetic throughput chart using `New-PSTerminalUISparkline`.

> **Note on Simulated Telemetry**: Host memory, CPU core count, OS, and terminal capabilities come live from `.NET` and PowerShell. The rolling throughput sparkline uses synthetic test samples clearly labeled `Simulated`.

Save as `system-dashboard.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$proc = Get-Process -Id $PID
$caps = Get-PSTerminalUICapability

$state = @{
    Throughput = [System.Collections.Generic.List[double]]@(18, 26, 21, 35, 48, 42, 55, 51)
    WorkingMb  = [Math]::Round($proc.WorkingSet64 / 1MB, 1)
    GcMb       = [Math]::Round([System.GC]::GetTotalMemory($false) / 1MB, 2)
    GaugeRatio = [Math]::Min(1.0, ($proc.WorkingSet64 / 512MB))
    TickCount  = 0
}

$app = New-PSTerminalUIApplication -Title 'System & Runtime Dashboard' -TickRateMs 250 -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
    if ($ev -is [PsterminalUiTickEvent]) {
        $st.TickCount++
        $p = Get-Process -Id $PID
        $st.WorkingMb = [Math]::Round($p.WorkingSet64 / 1MB, 1)
        $st.GcMb = [Math]::Round([System.GC]::GetTotalMemory($false) / 1MB, 2)
        $st.GaugeRatio = [Math]::Min(1.0, ($st.WorkingMb / 512.0))

        # Synthetic rolling metric clearly labeled as simulated load
        $syntheticPoint = [double](20 + (($st.TickCount * 13) % 70))
        $st.Throughput.Add($syntheticPoint)
        if ($st.Throughput.Count -gt 24) { $st.Throughput.RemoveAt(0) }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )

    $header = New-PSTerminalUIPanel -Title ' PSTerminalUI System & Runtime Dashboard ' -Child (
        New-PSTerminalUITextWidget -Text "PowerShell $($PSVersionTable.PSVersion) | OS: $($caps.OperatingSystem) | Logical CPUs: $([Environment]::ProcessorCount)" -Alignment Center
    )
    $frame.RenderWidget($header, $rows[0])

    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $rows[1] -Constraints @(
        (New-PSTerminalUIConstraint -Percentage 45),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $leftRows = Split-PSTerminalUILayout -Direction Vertical -Spacing 1 -Area $cols[0] -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1)
    )

    $gauge = New-PSTerminalUIGauge -Ratio $st.GaugeRatio -UseUnicode -Label "PID $PID Memory: $($st.WorkingMb) MB" -Block (New-PSTerminalUIBlock -Title 'Process Memory (Live)')
    $info = New-PSTerminalUIPanel -Title 'Terminal Capabilities' -Child (
        New-PSTerminalUIParagraph -Text "Terminal: $($caps.Term)`nColorDepth: $($caps.ColorDepth)`nUnicode: $($caps.SupportsUnicode)`nGC Heap: $($st.GcMb) MB" -Wrap
    )
    $spark = New-PSTerminalUISparkline -Data $st.Throughput.ToArray() -Max 100 -Block (New-PSTerminalUIBlock -Title 'Throughput History (Simulated)')

    $frame.RenderWidget($gauge, $leftRows[0])
    $frame.RenderWidget($info, $leftRows[1])
    $frame.RenderWidget($spark, $cols[1])
    $frame.RenderWidget((New-PSTerminalUIStatus -LeftText "Frame: $($frame.FrameCount)" -RightText 'q / Esc: Quit' -Level Info), $rows[2])
}

Start-PSTerminalUIApplication -Application $app
```

Run it:

```powershell
pwsh -NoProfile -File .\system-dashboard.ps1
```

Illustrative screen preview (84x14 terminal):

```text
╭─────────────────────── PSTerminalUI System & Runtime Dashboard ─────────────────────────╮
│             PowerShell 7.7.1 | OS: Windows | Logical CPUs: 16                    │
╰──────────────────────────────────────────────────────────────────────────────────╯
╭Process Memory (Live)───────────────╮ ╭Throughput History (Simulated)─────────────╮
│█████████████  PID 1234: 82.4 MB    │ │                 ▅  █   █                  │
╰────────────────────────────────────╯ │          ▃   ▆  █ ▂█ ▅ █                  │
╭Terminal Capabilities───────────────╮ │ ▁ ▃ ▂ ▄  █ ▄ █ ▇██ █ █ █                  │
│Terminal: xterm-256color            │ │ █ █ █ █ ▆█ █ █ ███ █ █ █                  │
│ColorDepth: TrueColor | GC: 4.12 MB │ │ █ █ █ █ ██ █ █ ███ █ █ █                  │
╰────────────────────────────────────╯ ╰───────────────────────────────────────────╯
Frame: 12                                                              q / Esc: Quit
```

---

## Tutorial 2: Live OS Process Monitor

This application queries `Get-Process`, renders the top 25 processes by working-set memory inside a scrollable `Table`, supports `Up`/`Down` selection, and refreshes on demand when pressing `r`.

Save as `process-monitor.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$table = New-PSTerminalUITable `
    -Header @('PID', 'Process Name', 'Memory (MB)', 'CPU (s)') `
    -Rows @() `
    -Widths @(
        (New-PSTerminalUIConstraint -Length 9),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 13),
        (New-PSTerminalUIConstraint -Length 10)
    ) `
    -Focused `
    -HighlightSymbol '> ' `
    -Block (New-PSTerminalUIBlock -Title ' Process Monitor (r: Refresh | Up/Down: Move | q: Quit) ')

$table.State.Select(0)

$refreshProcesses = {
    param($tbl)
    $tbl.Rows.Clear()
    $top = Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 25
    foreach ($proc in $top) {
        $memMb = [Math]::Round($proc.WorkingSet64 / 1MB, 1)
        $cpuSec = if ($null -ne $proc.CPU) { [Math]::Round($proc.CPU, 1) } else { 0.0 }
        $tbl.Rows.Add([PsterminalUiTableRow]::new([string[]]@("$($proc.Id)", $proc.ProcessName, "$memMb", "$cpuSec")))
    }
}

& $refreshProcesses $table
$state = @{ Table = $table; ProcessCount = @(Get-Process).Count }

$app = New-PSTerminalUIApplication -Title 'Process Monitor' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) {
            return 'Quit'
        }
        if ($ev.Character -eq 'r') {
            & $refreshProcesses $st.Table
            $st.ProcessCount = @(Get-Process).Count
            return
        }
        $null = $st.Table.HandleEvent($ev, $st)
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $frame.RenderWidget($st.Table, $rows[0])
    $frame.RenderWidget((New-PSTerminalUIStatus -LeftText "OS Processes: $($st.ProcessCount) (Top 25 shown)" -RightText 'r: Refresh | q: Exit'), $rows[1])
}

Start-PSTerminalUIApplication -Application $app
```

### Architecture Notes & Pitfalls Avoided

- Always pass strongly typed `[string[]]` cells into `[PsterminalUiTableRow]::new(...)` when updating rows dynamically in loops to avoid unwanted array unrolling under `Set-StrictMode`.
- Keep heavy `Get-Process` snapshots triggered either on user key (`r`) or throttled ticks rather than inside the `-View` callback so frame redraws remain responsive while scrolling.

- Continue to [Interactive Task Manager](/examples/task-manager)
