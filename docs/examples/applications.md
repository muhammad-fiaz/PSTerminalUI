---
title: System & Process Monitors
description: Build complete terminal system resource dashboards and live OS process monitors in pure PowerShell using Gauges, Sparklines, and Tables.
keywords:
  - PowerShell system monitor TUI
  - PowerShell process monitor table
  - New-PSTUIGauge Sparkline Table
  - PSTUI monitoring tutorial
---

# Building System & Process Monitors

Terminal dashboards excel at pairing real-time PowerShell cmdlet outputs (`Get-Process`, `[Environment]`, `.NET GC`) with structured multi-pane layouts and keyboard refresh controls. This tutorial builds two complete monitoring applications step by step directly in Markdown.

---

## Tutorial 1: System & Runtime Telemetry Dashboard

This script displays live PowerShell process memory inside a Unicode 8-step `Gauge`, host capabilities via `Get-PSTUICapability`, and a rolling synthetic throughput chart using `New-PSTUISparkline`.

> **Note on Simulated Telemetry**: Host memory, CPU core count, OS, and terminal capabilities come live from `.NET` and PowerShell. The rolling throughput sparkline uses synthetic test samples clearly labeled `Simulated`.

Save as `system-dashboard.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$proc = Get-Process -Id $PID
$caps = Get-PSTUICapability

$state = @{
    Throughput = [System.Collections.Generic.List[double]]@(18, 26, 21, 35, 48, 42, 55, 51)
    WorkingMb  = [Math]::Round($proc.WorkingSet64 / 1MB, 1)
    GcMb       = [Math]::Round([System.GC]::GetTotalMemory($false) / 1MB, 2)
    GaugeRatio = [Math]::Min(1.0, ($proc.WorkingSet64 / 512MB))
    TickCount  = 0
}

$app = New-PSTUIApplication -Title 'System & Runtime Dashboard' -TickRateMs 250 -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
    if ($ev -is [PstuiTickEvent]) {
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
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )

    $header = New-PSTUIPanel -Title ' PSTUI System & Runtime Dashboard ' -Child (
        New-PSTUITextWidget -Text "PowerShell $($PSVersionTable.PSVersion) | OS: $($caps.OperatingSystem) | Logical CPUs: $([Environment]::ProcessorCount)" -Alignment Center
    )
    $frame.RenderWidget($header, $rows[0])

    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $rows[1] -Constraints @(
        (New-PSTUIConstraint -Percentage 45),
        (New-PSTUIConstraint -Fill 1)
    )
    $leftRows = Split-PSTUILayout -Direction Vertical -Spacing 1 -Area $cols[0] -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1)
    )

    $gauge = New-PSTUIGauge -Ratio $st.GaugeRatio -UseUnicode -Label "PID $PID Memory: $($st.WorkingMb) MB" -Block (New-PSTUIBlock -Title 'Process Memory (Live)')
    $info = New-PSTUIPanel -Title 'Terminal Capabilities' -Child (
        New-PSTUIParagraph -Text "Terminal: $($caps.Term)`nColorDepth: $($caps.ColorDepth)`nUnicode: $($caps.SupportsUnicode)`nGC Heap: $($st.GcMb) MB" -Wrap
    )
    $spark = New-PSTUISparkline -Data $st.Throughput.ToArray() -Max 100 -Block (New-PSTUIBlock -Title 'Throughput History (Simulated)')

    $frame.RenderWidget($gauge, $leftRows[0])
    $frame.RenderWidget($info, $leftRows[1])
    $frame.RenderWidget($spark, $cols[1])
    $frame.RenderWidget((New-PSTUIStatus -LeftText "Frame: $($frame.FrameCount)" -RightText 'q / Esc: Quit' -Level Info), $rows[2])
}

Start-PSTUIApplication -Application $app
```

Run it:

```powershell
pwsh -NoProfile -File .\system-dashboard.ps1
```

Illustrative screen preview (84x14 terminal):

```text
╭─────────────────────── PSTUI System & Runtime Dashboard ─────────────────────────╮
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
Import-Module .\PSTUI.psd1 -Force

$table = New-PSTUITable `
    -Header @('PID', 'Process Name', 'Memory (MB)', 'CPU (s)') `
    -Rows @() `
    -Widths @(
        (New-PSTUIConstraint -Length 9),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 13),
        (New-PSTUIConstraint -Length 10)
    ) `
    -Focused `
    -HighlightSymbol '> ' `
    -Block (New-PSTUIBlock -Title ' Process Monitor (r: Refresh | Up/Down: Move | q: Quit) ')

$table.State.Select(0)

$refreshProcesses = {
    param($tbl)
    $tbl.Rows.Clear()
    $top = Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 25
    foreach ($proc in $top) {
        $memMb = [Math]::Round($proc.WorkingSet64 / 1MB, 1)
        $cpuSec = if ($null -ne $proc.CPU) { [Math]::Round($proc.CPU, 1) } else { 0.0 }
        $tbl.Rows.Add([PstuiTableRow]::new([string[]]@("$($proc.Id)", $proc.ProcessName, "$memMb", "$cpuSec")))
    }
}

& $refreshProcesses $table
$state = @{ Table = $table; ProcessCount = @(Get-Process).Count }

$app = New-PSTUIApplication -Title 'Process Monitor' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) {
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
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $frame.RenderWidget($st.Table, $rows[0])
    $frame.RenderWidget((New-PSTUIStatus -LeftText "OS Processes: $($st.ProcessCount) (Top 25 shown)" -RightText 'r: Refresh | q: Exit'), $rows[1])
}

Start-PSTUIApplication -Application $app
```

### Architecture Notes & Pitfalls Avoided

- Always pass strongly typed `[string[]]` cells into `[PstuiTableRow]::new(...)` when updating rows dynamically in loops to avoid unwanted array unrolling under `Set-StrictMode`.
- Keep heavy `Get-Process` snapshots triggered either on user key (`r`) or throttled ticks rather than inside the `-View` callback so frame redraws remain responsive while scrolling.

- Continue to [Interactive Task Manager](/examples/task-manager)
