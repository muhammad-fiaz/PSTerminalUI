<#
.SYNOPSIS
    Illustrates event routing order across Update, OnEvent, KeyMap, and Focus handlers.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/input
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ Log = 'Waiting for events...' }
$app = New-PSTerminalUIApplication -Title 'Interaction: Event Pipeline' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -OnEvent {
    param($ev, $st)
    $st.Log = "Handled in OnEvent: $($ev.Kind) (Timestamp=$($ev.Timestamp.ToString('HH:mm:ss')))"
} -View {
    param($f, $st)
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Event Routing Log (q to quit)' -Child (New-PSTerminalUITextWidget -Text $st.Log)), $f.Area)
}
Start-PSTerminalUIApplication -Application $app
