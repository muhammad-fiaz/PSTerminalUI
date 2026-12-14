<#
.SYNOPSIS
    Demonstrates OnStart, OnStop, Inline ViewportMode, and clean shutdown lifecycles.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/lifecycle
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ Phase = 'Init'; Events = [System.Collections.Generic.List[string]]::new() }
$app = New-PSTUIApplication -Title 'Advanced: Lifecycle' -Backend $Backend -MaxFrames $MaxFrames -ViewportMode Inline -InlineHeight 6 -State $state -OnStart {
    param($s)
    $s.Phase = 'Running'
    $s.Events.Add('OnStart executed')
} -OnStop {
    param($s)
    $s.Phase = 'Stopped'
    $s.Events.Add('OnStop executed before Backend.Restore()')
} -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s)
    $p = New-PSTUIParagraph -Text "Inline Viewport Lifecycle: $($s.Phase) | Frame #$($f.FrameCount)`n$($s.Events -join ' -> ')`nPress q to stop cleanly" -Block (New-PSTUIBlock -Title ' Inline App ')
    $f.RenderWidget($p, $f.Area)
}
Start-PSTUIApplication -Application $app
