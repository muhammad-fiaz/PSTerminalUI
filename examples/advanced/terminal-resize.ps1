<#
.SYNOPSIS
    Handles dynamic PsterminalUiResizeEvent notifications and recalculates responsive boundaries live.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/responsive-layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ ResizeCount = 0; History = [System.Collections.Generic.List[string]]::new() }
$app = New-PSTerminalUIApplication -Title 'Advanced: Terminal Resize' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiResizeEvent]) {
        $s.ResizeCount++
        $s.History.Insert(0, "Resize #$($s.ResizeCount): $($e.Width)x$($e.Height)")
    }
    elseif ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s)
    $body = "Live Viewport: $($f.Area.Width)x$($f.Area.Height)`nResize Events: $($s.ResizeCount)`n`n" + ($s.History -join "`n")
    $f.RenderWidget((New-PSTerminalUIParagraph -Text $body -Wrap -Block (New-PSTerminalUIBlock -Title ' Resize Monitor (q to exit) ')), $f.Area)
}
Start-PSTerminalUIApplication -Application $app
