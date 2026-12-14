<#
.SYNOPSIS
    Interactive Button widget handling Enter, Space, and Left Mouse Clicks.
.DESCRIPTION
    Increments a counter whenever the focused button is activated via keyboard or mouse.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$state = @{ Clicks = 0 }
$btn = New-PSTUIButton -Label 'Increment Counter' -Focused -OnClick { param($b, $ctx) $ctx.Clicks++ }
$app = New-PSTUIApplication -Title 'Widget: Button' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $btn.HandleEvent($e, $s)
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Length 3))
    $f.RenderWidget($btn, $rows[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'Counter' -Child (New-PSTUITextWidget -Text "Clicks: $($s.Clicks) (Press Space/Enter or Click, q to quit)")), $rows[1])
}
Start-PSTUIApplication -Application $app
