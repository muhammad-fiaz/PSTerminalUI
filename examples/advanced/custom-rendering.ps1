<#
.SYNOPSIS
    Direct cell buffer manipulation inside a Frame View callback alongside Invoke-PSTerminalUIRender.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/rendering
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'Advanced: Custom Buffer Rendering' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $blk = New-PSTerminalUIBlock -Title ' Custom RGB Gradient Strip ' -BorderType Rounded
    Invoke-PSTerminalUIRender -Frame $f -Widget $blk -Area $f.Area
    $inner = $blk.Inner($f.Area)
    if ($inner.IsEmpty()) { return }

    for ($x = 0; $x -lt $inner.Width; $x++) {
        $ratio = if ($inner.Width -le 1) { 0.0 } else { [double]$x / ($inner.Width - 1) }
        $r = [byte][Math]::Round(30 + $ratio * 200)
        $g = [byte][Math]::Round(180 - $ratio * 90)
        $b = [byte]240
        $cellStyle = New-PSTerminalUIStyle -Foreground White -Background (New-PSTerminalUIColor -R $r -G $g -B $b)
        $null = $f.Buffer.SetStringN($inner.X + $x, $inner.Y, ' ', 1, $cellStyle)
    }
    $null = $f.Buffer.SetStringN($inner.X, [Math]::Min($inner.Bottom() - 1, $inner.Y + 2), "Rendered directly to Frame.Buffer (Frame #$($f.FrameCount)) | q exits", $inner.Width, (New-PSTerminalUIStyle -Bold))
}
Start-PSTerminalUIApplication -Application $app
