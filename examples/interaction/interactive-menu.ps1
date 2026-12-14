<#
.SYNOPSIS
    Interactive menu workspace triggering dynamic notifications and pane switches.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ Detail = 'Select any menu action with Up/Down + Enter.' }
$menu = New-PSTUIMenu -Focused -Block (New-PSTUIBlock -Title ' Actions ') -Items @(
    @{ Label = 'Inspect Capabilities'; Shortcut = 'C' },
    @{ Label = 'Trigger Notification'; Shortcut = 'N' },
    @{ Separator = $true },
    @{ Label = 'Exit Application'; Shortcut = 'q' }
) -OnSelect {
    param($i, $item, $m, $ctx)
    switch ($item.Label) {
        'Inspect Capabilities' {
            $caps = Get-PSTUICapability
            $ctx.State.Detail = "OS=$($caps.OperatingSystem) Depth=$($caps.ColorDepth) Unicode=$($caps.SupportsUnicode)"
        }
        'Trigger Notification' {
            $ctx.App.Notify('Menu Action', 'Triggered cleanly from Menu callback.', [PstuiStatusLevel]::Info, 3.0)
            $ctx.State.Detail = 'Notification queued.'
        }
        'Exit Application' { $ctx.App.Stop() }
    }
}
$app = New-PSTUIApplication -Title 'Interaction: Menu Workspace' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $menu.HandleEvent($e, @{ State = $s; App = $a })
} -View {
    param($f, $s)
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 32), (New-PSTUIConstraint -Fill 1))
    $f.RenderWidget($menu, $cols[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'Action Output' -Child (New-PSTUIParagraph -Text $s.Detail -Wrap)), $cols[1])
}
Start-PSTUIApplication -Application $app
