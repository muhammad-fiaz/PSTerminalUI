<#
.SYNOPSIS
    Centered Modal and Dialog confirmation overlay layered cleanly via Stack.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/overlay
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ Choice = 'Pending'; Dialog = $null }
$state.Dialog = New-PSTerminalUIDialog -Title 'Confirm Restart' -Message 'Restart background worker service now?' -Buttons @('Restart', 'Cancel') -OnResult {
    param($res)
    $state.Choice = $res
}
$app = New-PSTerminalUIApplication -Title 'Widget: Dialog & Modal' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Character -eq 'q') { return 'Quit' }
    if ($s.Dialog.IsOpen) { $null = $s.Dialog.HandleEvent($e, $s) }
} -View {
    param($f, $s)
    $bg = New-PSTerminalUIPanel -Title 'Background View' -Child (New-PSTerminalUITextWidget -Text "Dialog Choice: $($s.Choice) | q exits")
    if ($s.Dialog.IsOpen) {
        $f.RenderWidget((New-PSTerminalUIStack -Children @($bg, $s.Dialog)), $f.Area)
    }
    else {
        $f.RenderWidget($bg, $f.Area)
    }
}
Start-PSTerminalUIApplication -Application $app
