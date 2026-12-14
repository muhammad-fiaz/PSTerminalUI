<#
.SYNOPSIS
    Interactive Button widget handling Enter, Space, and Left Mouse Clicks.
.DESCRIPTION
    Increments a counter whenever the focused button is activated via keyboard or mouse.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ Clicks = 0 }
$btn = New-PSTerminalUIButton -Label 'Increment Counter' -Focused -OnClick { param($b, $ctx) $ctx.Clicks++ }
$app = New-PSTerminalUIApplication -Title 'Widget: Button' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $btn.HandleEvent($e, $s)
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 3))
    $f.RenderWidget($btn, $rows[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Counter' -Child (New-PSTerminalUITextWidget -Text "Clicks: $($s.Clicks) (Press Space/Enter or Click, q to quit)")), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
