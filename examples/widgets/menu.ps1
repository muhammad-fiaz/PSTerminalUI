<#
.SYNOPSIS
    Action Menu widget with shortcut display, separators, and disabled items.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ Selected = 'None' }
$menu = New-PSTerminalUIMenu -Focused -Block (New-PSTerminalUIBlock -Title ' Command Menu ') -Items @(
    @{ Label = 'Create'; Shortcut = 'Ctrl+N' },
    @{ Label = 'Refresh'; Shortcut = 'F5' },
    @{ Separator = $true },
    @{ Label = 'Disabled'; Disabled = $true },
    @{ Label = 'Exit'; Shortcut = 'q' }
) -OnSelect { param($i, $item, $m, $ctx) if ($item.Label -eq 'Exit') { $ctx.App.Stop() } else { $ctx.State.Selected = $item.Label } }
$app = New-PSTerminalUIApplication -Title 'Widget: Menu' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $menu.HandleEvent($e, @{ State = $s; App = $a })
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget($menu, $rows[0])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "Chosen: $($s.Selected)" -RightText 'Enter: Activate | q: Exit'), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
