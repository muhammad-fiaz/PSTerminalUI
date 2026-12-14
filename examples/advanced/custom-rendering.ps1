<#
.SYNOPSIS
    Direct cell buffer manipulation inside a Frame View callback alongside Invoke-PSTUIRender.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/rendering
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'Advanced: Custom Buffer Rendering' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $blk = New-PSTUIBlock -Title ' Custom RGB Gradient Strip ' -BorderType Rounded
    Invoke-PSTUIRender -Frame $f -Widget $blk -Area $f.Area
    $inner = $blk.Inner($f.Area)
    if ($inner.IsEmpty()) { return }

    for ($x = 0; $x -lt $inner.Width; $x++) {
        $ratio = if ($inner.Width -le 1) { 0.0 } else { [double]$x / ($inner.Width - 1) }
        $r = [byte][Math]::Round(30 + $ratio * 200)
        $g = [byte][Math]::Round(180 - $ratio * 90)
        $b = [byte]240
        $cellStyle = New-PSTUIStyle -Foreground White -Background (New-PSTUIColor -R $r -G $g -B $b)
        $null = $f.Buffer.SetStringN($inner.X + $x, $inner.Y, ' ', 1, $cellStyle)
    }
    $null = $f.Buffer.SetStringN($inner.X, [Math]::Min($inner.Bottom() - 1, $inner.Y + 2), "Rendered directly to Frame.Buffer (Frame #$($f.FrameCount)) | q exits", $inner.Width, (New-PSTUIStyle -Bold))
}
Start-PSTUIApplication -Application $app
