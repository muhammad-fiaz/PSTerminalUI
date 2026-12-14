<#
.SYNOPSIS
    Action Menu widget with shortcut display, separators, and disabled items.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$state = @{ Selected = 'None' }
$menu = New-PSTUIMenu -Focused -Block (New-PSTUIBlock -Title ' Command Menu ') -Items @(
    @{ Label = 'Create'; Shortcut = 'Ctrl+N' },
    @{ Label = 'Refresh'; Shortcut = 'F5' },
    @{ Separator = $true },
    @{ Label = 'Disabled'; Disabled = $true },
    @{ Label = 'Exit'; Shortcut = 'q' }
) -OnSelect { param($i, $item, $m, $ctx) if ($item.Label -eq 'Exit') { $ctx.App.Stop() } else { $ctx.State.Selected = $item.Label } }
$app = New-PSTUIApplication -Title 'Widget: Menu' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $menu.HandleEvent($e, @{ State = $s; App = $a })
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget($menu, $rows[0])
    $f.RenderWidget((New-PSTUIStatus -LeftText "Chosen: $($s.Selected)" -RightText 'Enter: Activate | q: Exit'), $rows[1])
}
Start-PSTUIApplication -Application $app
