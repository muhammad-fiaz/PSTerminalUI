<#
.SYNOPSIS
    Repeatable performance benchmark for PSTerminalUI buffer, diff, layout, ANSI encoding, and widget rendering.
.PARAMETER Iterations
    Number of benchmark iterations per workload (default: 100).
.PARAMETER Width
    Simulated terminal width in columns (default: 120).
.PARAMETER Height
    Simulated terminal height in rows (default: 40).
.EXAMPLE
    pwsh -NoProfile -File .\tests\Benchmarks\RenderBenchmark.ps1 -Iterations 100
#>
[CmdletBinding()]
param(
    [Parameter()]
    [ValidateRange(1, 10000)]
    [int]$Iterations = 100,

    [Parameter()]
    [ValidateRange(20, 400)]
    [int]$Width = 120,

    [Parameter()]
    [ValidateRange(10, 200)]
    [int]$Height = 40
)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -Force

function Measure-PSTerminalUIBenchmark {
    param(
        [string]$Name,
        [int]$Count,
        [scriptblock]$Work
    )

    # Warm up PowerShell JIT / caches before timing
    & $Work
    [System.GC]::Collect()

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    for ($i = 0; $i -lt $Count; $i++) {
        & $Work
    }
    $sw.Stop()

    [PSCustomObject]@{
        Benchmark   = $Name
        Iterations  = $Count
        TotalMs     = [Math]::Round($sw.Elapsed.TotalMilliseconds, 2)
        MeanMs      = [Math]::Round($sw.Elapsed.TotalMilliseconds / $Count, 3)
        OpsPerSec   = [Math]::Round($Count / [Math]::Max(0.0001, $sw.Elapsed.TotalSeconds), 1)
    }
}

$results = [System.Collections.Generic.List[object]]::new()
$area = New-PSTerminalUIRect -X 0 -Y 0 -Width $Width -Height $Height
$style = New-PSTerminalUIStyle -Foreground Cyan -Background '#0F172A' -Bold

# 1. Buffer ASCII SetStringN across rows
$bufAscii = New-PSTerminalUIBuffer -Area $area
$sampleAscii = ('X' * [Math]::Min($Width, 100))
$results.Add((Measure-PSTerminalUIBenchmark -Name "Buffer SetStringN ASCII (${Width}x${Height})" -Count $Iterations -Work {
    for ($r = 0; $r -lt $Height; $r++) {
        $null = $bufAscii.SetStringN(0, $r, $sampleAscii, $Width, $style)
    }
}))

# 2. Buffer Diff: 0% changed (idle frame)
$bufA = New-PSTerminalUIBuffer -Area $area
$bufB = New-PSTerminalUIBuffer -Area $area
for ($r = 0; $r -lt $Height; $r++) {
    $null = $bufA.SetStringN(0, $r, "Row $r payload text benchmark line", $Width, $style)
    $null = $bufB.SetStringN(0, $r, "Row $r payload text benchmark line", $Width, $style)
}
$results.Add((Measure-PSTerminalUIBenchmark -Name "Buffer Diff 0% dirty (${Width}x${Height})" -Count $Iterations -Work {
    $null = $bufA.Diff($bufB)
}))

# 3. Buffer Diff: 10% rows dirty + ANSI batch encode
$bufDirty = New-PSTerminalUIBuffer -Area $area
for ($r = 0; $r -lt $Height; $r++) {
    $txt = if (($r % 10) -eq 0) { "Row $r UPDATED live metric 99.4%" } else { "Row $r payload text benchmark line" }
    $null = $bufDirty.SetStringN(0, $r, $txt, $Width, $style)
}
$caps = Get-PSTerminalUICapability -Environment @{ TERM = 'xterm-256color'; COLORTERM = 'truecolor' }
$results.Add((Measure-PSTerminalUIBenchmark -Name "Buffer Diff + ANSI 10% dirty (${Width}x${Height})" -Count $Iterations -Work {
    $u = $bufA.Diff($bufDirty)
    $null = [PsterminalUiAnsiProtocol]::RenderDiffBatch($u, $caps)
}))

# 4. Layout calculation (cache cleared vs cached)
$layout = New-PSTerminalUILayout -Direction Vertical -Spacing 1 -Constraints @(
    (New-PSTerminalUIConstraint -Length 3),
    (New-PSTerminalUIConstraint -Min 8),
    (New-PSTerminalUIConstraint -Fill 1),
    (New-PSTerminalUIConstraint -Length 1)
)
$results.Add((Measure-PSTerminalUIBenchmark -Name 'Layout Split (Uncached)' -Count $Iterations -Work {
    [PsterminalUiLayout]::ClearCache()
    $null = $layout.Split($area)
}))
$results.Add((Measure-PSTerminalUIBenchmark -Name 'Layout Split (Cached)' -Count $Iterations -Work {
    $null = $layout.Split($area)
}))

# 5. Full headless dashboard frame render via TestBackend
$backend = New-PSTerminalUITestBackend -Width $Width -Height $Height
$terminal = [PsterminalUiTerminal]::new($backend)
$rows = for ($i = 1; $i -le 15; $i++) { ,@("worker-$i", 'Healthy', "$((10 + $i * 3) % 95)%", "$($i * 12) ms") }
$table = New-PSTerminalUITable -Header @('Service', 'State', 'CPU', 'Latency') -Rows $rows -Widths @(
    (New-PSTerminalUIConstraint -Fill 2),
    (New-PSTerminalUIConstraint -Length 12),
    (New-PSTerminalUIConstraint -Length 8),
    (New-PSTerminalUIConstraint -Length 12)
) -Block (New-PSTerminalUIBlock -Title 'Services' -BorderType Rounded)
$gauge = New-PSTerminalUIGauge -Percent 72.5 -UseUnicode -Block (New-PSTerminalUIBlock -Title 'Cluster Load')
$spark = New-PSTerminalUISparkline -Data @(12, 18, 15, 25, 42, 38, 60, 55, 72, 68) -Block (New-PSTerminalUIBlock -Title 'Throughput')
$outerLayout = New-PSTerminalUILayout -Direction Vertical -Constraints @(
    (New-PSTerminalUIConstraint -Length 3),
    (New-PSTerminalUIConstraint -Fill 1),
    (New-PSTerminalUIConstraint -Length 4)
)
$tick = 0
$results.Add((Measure-PSTerminalUIBenchmark -Name "Full Composite Dashboard Render (${Width}x${Height})" -Count $Iterations -Work {
    $script:benchTick = ($script:benchTick + 1) % 100
    $gauge.SetPercent([double]$script:benchTick)
    $null = $terminal.Draw({
        param($frame)
        $parts = $outerLayout.Split($frame.Area)
        $frame.RenderWidget($gauge, $parts[0])
        $frame.RenderWidget($table, $parts[1])
        $frame.RenderWidget($spark, $parts[2])
    })
}))

$results | Format-Table -AutoSize
