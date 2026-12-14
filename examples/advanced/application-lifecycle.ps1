<#
.SYNOPSIS
    Demonstrates OnStart, OnStop, Inline ViewportMode, and clean shutdown lifecycles.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/lifecycle
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ Phase = 'Init'; Events = [System.Collections.Generic.List[string]]::new() }
$app = New-PSTerminalUIApplication -Title 'Advanced: Lifecycle' -Backend $Backend -MaxFrames $MaxFrames -ViewportMode Inline -InlineHeight 6 -State $state -OnStart {
    param($s)
    $s.Phase = 'Running'
    $s.Events.Add('OnStart executed')
} -OnStop {
    param($s)
    $s.Phase = 'Stopped'
    $s.Events.Add('OnStop executed before Backend.Restore()')
} -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s)
    $p = New-PSTerminalUIParagraph -Text "Inline Viewport Lifecycle: $($s.Phase) | Frame #$($f.FrameCount)`n$($s.Events -join ' -> ')`nPress q to stop cleanly" -Block (New-PSTerminalUIBlock -Title ' Inline App ')
    $f.RenderWidget($p, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
