<#
.SYNOPSIS
    Complete System Dashboard TUI application built natively with PSTerminalUI.
.DESCRIPTION
    Displays live local runtime & PowerShell process metrics (.NET GC/WorkingSet, OS, CPU count,
    detected terminal capabilities) alongside a clearly labeled simulated throughput sparkline.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$proc = Get-Process -Id $PID
$caps = Get-PSTerminalUICapability
$state = @{
    Throughput = [System.Collections.Generic.List[double]]@(18, 26, 21, 35, 48, 42, 55, 51)
    GaugeRatio = 0.25
    WorkingMb  = [Math]::Round($proc.WorkingSet64 / 1MB, 1)
    GcMb       = [Math]::Round([System.GC]::GetTotalMemory($false) / 1MB, 2)
    TickCount  = 0
}

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - System Dashboard' -Backend $Backend -MaxFrames $MaxFrames -TickRateMs 250 -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    if ($e -is [PsterminalUiTickEvent]) {
        $s.TickCount++
        $p = Get-Process -Id $PID
        $s.WorkingMb = [Math]::Round($p.WorkingSet64 / 1MB, 1)
        $s.GcMb = [Math]::Round([System.GC]::GetTotalMemory($false) / 1MB, 2)
        # Simulated rolling telemetry point clearly marked as synthetic load.
        $nextSample = 20 + (($s.TickCount * 13) % 70)
        $s.Throughput.Add([double]$nextSample)
        if ($s.Throughput.Count -gt 24) { $s.Throughput.RemoveAt(0) }
        $s.GaugeRatio = [Math]::Min(1.0, ($s.WorkingMb / 512.0))
    }
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $header = New-PSTerminalUIPanel -Title ' PSTerminalUI System & Runtime Dashboard ' -Child (
        New-PSTerminalUITextWidget -Text "PowerShell $($PSVersionTable.PSVersion) | OS: $($caps.OperatingSystem) | Logical CPUs: $([Environment]::ProcessorCount)" -Alignment Center
    )
    $f.RenderWidget($header, $rows[0])

    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $rows[1] -Constraints @(
        (New-PSTerminalUIConstraint -Percentage 45),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $leftRows = Split-PSTerminalUILayout -Direction Vertical -Spacing 1 -Area $cols[0] -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $gauge = New-PSTerminalUIGauge -Ratio $s.GaugeRatio -UseUnicode -Label "PID $PID Memory: $($s.WorkingMb) MB" -Block (New-PSTerminalUIBlock -Title 'Process Memory (Live)')
    $info = New-PSTerminalUIPanel -Title 'Terminal Capabilities' -Child (
        New-PSTerminalUIParagraph -Text "Terminal: $($caps.Term)`nProgram: $($caps.TerminalProgram)`nColorDepth: $($caps.ColorDepth)`nUnicode: $($caps.SupportsUnicode)`nGC Heap: $($s.GcMb) MB" -Wrap
    )
    $f.RenderWidget($gauge, $leftRows[0])
    $f.RenderWidget($info, $leftRows[1])

    $spark = New-PSTerminalUISparkline -Data $s.Throughput.ToArray() -Max 100 -Block (New-PSTerminalUIBlock -Title 'Simulated Throughput Index (Synthetic)')
    $f.RenderWidget($spark, $cols[1])

    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "Frames: $($f.FrameCount)" -RightText 'q / Esc: Quit' -Level Info), $rows[2])
}
Start-PSTerminalUIApplication -Application $app
