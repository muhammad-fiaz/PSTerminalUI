<#
.SYNOPSIS
    Repeatable performance benchmark for PSTUI buffer, diff, layout, ANSI encoding, and widget rendering.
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
Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -Force

function Measure-PSTUIBenchmark {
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
$area = New-PSTUIRect -X 0 -Y 0 -Width $Width -Height $Height
$style = New-PSTUIStyle -Foreground Cyan -Background '#0F172A' -Bold

# 1. Buffer ASCII SetStringN across rows
$bufAscii = New-PSTUIBuffer -Area $area
$sampleAscii = ('X' * [Math]::Min($Width, 100))
$results.Add((Measure-PSTUIBenchmark -Name "Buffer SetStringN ASCII (${Width}x${Height})" -Count $Iterations -Work {
    for ($r = 0; $r -lt $Height; $r++) {
        $null = $bufAscii.SetStringN(0, $r, $sampleAscii, $Width, $style)
    }
}))

# 2. Buffer Diff: 0% changed (idle frame)
$bufA = New-PSTUIBuffer -Area $area
$bufB = New-PSTUIBuffer -Area $area
for ($r = 0; $r -lt $Height; $r++) {
    $null = $bufA.SetStringN(0, $r, "Row $r payload text benchmark line", $Width, $style)
    $null = $bufB.SetStringN(0, $r, "Row $r payload text benchmark line", $Width, $style)
}
$results.Add((Measure-PSTUIBenchmark -Name "Buffer Diff 0% dirty (${Width}x${Height})" -Count $Iterations -Work {
    $null = $bufA.Diff($bufB)
}))

# 3. Buffer Diff: 10% rows dirty + ANSI batch encode
$bufDirty = New-PSTUIBuffer -Area $area
for ($r = 0; $r -lt $Height; $r++) {
    $txt = if (($r % 10) -eq 0) { "Row $r UPDATED live metric 99.4%" } else { "Row $r payload text benchmark line" }
    $null = $bufDirty.SetStringN(0, $r, $txt, $Width, $style)
}
$caps = Get-PSTUICapability -Environment @{ TERM = 'xterm-256color'; COLORTERM = 'truecolor' }
$results.Add((Measure-PSTUIBenchmark -Name "Buffer Diff + ANSI 10% dirty (${Width}x${Height})" -Count $Iterations -Work {
    $u = $bufA.Diff($bufDirty)
    $null = [PstuiAnsiProtocol]::RenderDiffBatch($u, $caps)
}))

# 4. Layout calculation (cache cleared vs cached)
$layout = New-PSTUILayout -Direction Vertical -Spacing 1 -Constraints @(
    (New-PSTUIConstraint -Length 3),
    (New-PSTUIConstraint -Min 8),
    (New-PSTUIConstraint -Fill 1),
    (New-PSTUIConstraint -Length 1)
)
$results.Add((Measure-PSTUIBenchmark -Name 'Layout Split (Uncached)' -Count $Iterations -Work {
    [PstuiLayout]::ClearCache()
    $null = $layout.Split($area)
}))
$results.Add((Measure-PSTUIBenchmark -Name 'Layout Split (Cached)' -Count $Iterations -Work {
    $null = $layout.Split($area)
}))

# 5. Full headless dashboard frame render via TestBackend
$backend = New-PSTUITestBackend -Width $Width -Height $Height
$terminal = [PstuiTerminal]::new($backend)
$rows = for ($i = 1; $i -le 15; $i++) { ,@("worker-$i", 'Healthy', "$((10 + $i * 3) % 95)%", "$($i * 12) ms") }
$table = New-PSTUITable -Header @('Service', 'State', 'CPU', 'Latency') -Rows $rows -Widths @(
    (New-PSTUIConstraint -Fill 2),
    (New-PSTUIConstraint -Length 12),
    (New-PSTUIConstraint -Length 8),
    (New-PSTUIConstraint -Length 12)
) -Block (New-PSTUIBlock -Title 'Services' -BorderType Rounded)
$gauge = New-PSTUIGauge -Percent 72.5 -UseUnicode -Block (New-PSTUIBlock -Title 'Cluster Load')
$spark = New-PSTUISparkline -Data @(12, 18, 15, 25, 42, 38, 60, 55, 72, 68) -Block (New-PSTUIBlock -Title 'Throughput')
$outerLayout = New-PSTUILayout -Direction Vertical -Constraints @(
    (New-PSTUIConstraint -Length 3),
    (New-PSTUIConstraint -Fill 1),
    (New-PSTUIConstraint -Length 4)
)
$tick = 0
$results.Add((Measure-PSTUIBenchmark -Name "Full Composite Dashboard Render (${Width}x${Height})" -Count $Iterations -Work {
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
