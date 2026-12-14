<#
.SYNOPSIS
    Illustrates event routing order across Update, OnEvent, KeyMap, and Focus handlers.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/input
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ Log = 'Waiting for events...' }
$app = New-PSTUIApplication -Title 'Interaction: Event Pipeline' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -OnEvent {
    param($ev, $st)
    $st.Log = "Handled in OnEvent: $($ev.Kind) (Timestamp=$($ev.Timestamp.ToString('HH:mm:ss')))"
} -View {
    param($f, $st)
    $f.RenderWidget((New-PSTUIPanel -Title 'Event Routing Log (q to quit)' -Child (New-PSTUITextWidget -Text $st.Log)), $f.Area)
}
Start-PSTUIApplication -Application $app
