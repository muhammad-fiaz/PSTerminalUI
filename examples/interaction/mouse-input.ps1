<#
.SYNOPSIS
    Enables SGR mouse capture and dispatches clicks, scrolls, and hover coordinates cleanly.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/mouse
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ Clicks = 0; LastMouse = 'Click Button or Scroll inside viewport (Esc/q exits)' }
$btn = New-PSTerminalUIButton -Label 'Click Target' -Focused -OnClick { param($b, $st) $st.Clicks++ }
$app = New-PSTerminalUIApplication -Title 'Interaction: Mouse Input' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    if ($e -is [PsterminalUiMouseEvent]) {
        $s.LastMouse = "Mouse $($e.Action) Button=$($e.Button) at ($($e.X), $($e.Y))"
        $null = $btn.HandleEvent($e, $s)
    }
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Fill 1))
    $f.RenderWidget($btn, $rows[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Mouse Diagnostics' -Child (New-PSTerminalUITextWidget -Text "$($s.LastMouse)`nClicks=$($s.Clicks)")), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
