<#
.SYNOPSIS
    Interactive menu workspace triggering dynamic notifications and pane switches.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ Detail = 'Select any menu action with Up/Down + Enter.' }
$menu = New-PSTerminalUIMenu -Focused -Block (New-PSTerminalUIBlock -Title ' Actions ') -Items @(
    @{ Label = 'Inspect Capabilities'; Shortcut = 'C' },
    @{ Label = 'Trigger Notification'; Shortcut = 'N' },
    @{ Separator = $true },
    @{ Label = 'Exit Application'; Shortcut = 'q' }
) -OnSelect {
    param($i, $item, $m, $ctx)
    switch ($item.Label) {
        'Inspect Capabilities' {
            $caps = Get-PSTerminalUICapability
            $ctx.State.Detail = "OS=$($caps.OperatingSystem) Depth=$($caps.ColorDepth) Unicode=$($caps.SupportsUnicode)"
        }
        'Trigger Notification' {
            $ctx.App.Notify('Menu Action', 'Triggered cleanly from Menu callback.', [PsterminalUiStatusLevel]::Info, 3.0)
            $ctx.State.Detail = 'Notification queued.'
        }
        'Exit Application' { $ctx.App.Stop() }
    }
}
$app = New-PSTerminalUIApplication -Title 'Interaction: Menu Workspace' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $menu.HandleEvent($e, @{ State = $s; App = $a })
} -View {
    param($f, $s)
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 32), (New-PSTerminalUIConstraint -Fill 1))
    $f.RenderWidget($menu, $cols[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Action Output' -Child (New-PSTerminalUIParagraph -Text $s.Detail -Wrap)), $cols[1])
}
Start-PSTerminalUIApplication -Application $app
