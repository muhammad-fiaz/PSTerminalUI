<#
.SYNOPSIS
    Complete System Dashboard TUI application built natively with PSTUI.
.DESCRIPTION
    Displays live local runtime & PowerShell process metrics (.NET GC/WorkingSet, OS, CPU count,
    detected terminal capabilities) alongside a clearly labeled simulated throughput sparkline.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$proc = Get-Process -Id $PID
$caps = Get-PSTUICapability
$state = @{
    Throughput = [System.Collections.Generic.List[double]]@(18, 26, 21, 35, 48, 42, 55, 51)
    GaugeRatio = 0.25
    WorkingMb  = [Math]::Round($proc.WorkingSet64 / 1MB, 1)
    GcMb       = [Math]::Round([System.GC]::GetTotalMemory($false) / 1MB, 2)
    TickCount  = 0
}

$app = New-PSTUIApplication -Title 'PSTUI - System Dashboard' -Backend $Backend -MaxFrames $MaxFrames -TickRateMs 250 -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    if ($e -is [PstuiTickEvent]) {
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
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $header = New-PSTUIPanel -Title ' PSTUI System & Runtime Dashboard ' -Child (
        New-PSTUITextWidget -Text "PowerShell $($PSVersionTable.PSVersion) | OS: $($caps.OperatingSystem) | Logical CPUs: $([Environment]::ProcessorCount)" -Alignment Center
    )
    $f.RenderWidget($header, $rows[0])

    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $rows[1] -Constraints @(
        (New-PSTUIConstraint -Percentage 45),
        (New-PSTUIConstraint -Fill 1)
    )
    $leftRows = Split-PSTUILayout -Direction Vertical -Spacing 1 -Area $cols[0] -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1)
    )
    $gauge = New-PSTUIGauge -Ratio $s.GaugeRatio -UseUnicode -Label "PID $PID Memory: $($s.WorkingMb) MB" -Block (New-PSTUIBlock -Title 'Process Memory (Live)')
    $info = New-PSTUIPanel -Title 'Terminal Capabilities' -Child (
        New-PSTUIParagraph -Text "Terminal: $($caps.Term)`nProgram: $($caps.TerminalProgram)`nColorDepth: $($caps.ColorDepth)`nUnicode: $($caps.SupportsUnicode)`nGC Heap: $($s.GcMb) MB" -Wrap
    )
    $f.RenderWidget($gauge, $leftRows[0])
    $f.RenderWidget($info, $leftRows[1])

    $spark = New-PSTUISparkline -Data $s.Throughput.ToArray() -Max 100 -Block (New-PSTUIBlock -Title 'Simulated Throughput Index (Synthetic)')
    $f.RenderWidget($spark, $cols[1])

    $f.RenderWidget((New-PSTUIStatus -LeftText "Frames: $($f.FrameCount)" -RightText 'q / Esc: Quit' -Level Info), $rows[2])
}
Start-PSTUIApplication -Application $app
