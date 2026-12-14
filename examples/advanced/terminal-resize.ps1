<#
.SYNOPSIS
    Handles dynamic PstuiResizeEvent notifications and recalculates responsive boundaries live.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/responsive-layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ ResizeCount = 0; History = [System.Collections.Generic.List[string]]::new() }
$app = New-PSTUIApplication -Title 'Advanced: Terminal Resize' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiResizeEvent]) {
        $s.ResizeCount++
        $s.History.Insert(0, "Resize #$($s.ResizeCount): $($e.Width)x$($e.Height)")
    }
    elseif ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s)
    $body = "Live Viewport: $($f.Area.Width)x$($f.Area.Height)`nResize Events: $($s.ResizeCount)`n`n" + ($s.History -join "`n")
    $f.RenderWidget((New-PSTUIParagraph -Text $body -Wrap -Block (New-PSTUIBlock -Title ' Resize Monitor (q to exit) ')), $f.Area)
}
Start-PSTUIApplication -Application $app
