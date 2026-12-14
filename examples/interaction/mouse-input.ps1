<#
.SYNOPSIS
    Enables SGR mouse capture and dispatches clicks, scrolls, and hover coordinates cleanly.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/mouse
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ Clicks = 0; LastMouse = 'Click Button or Scroll inside viewport (Esc/q exits)' }
$btn = New-PSTUIButton -Label 'Click Target' -Focused -OnClick { param($b, $st) $st.Clicks++ }
$app = New-PSTUIApplication -Title 'Interaction: Mouse Input' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    if ($e -is [PstuiMouseEvent]) {
        $s.LastMouse = "Mouse $($e.Action) Button=$($e.Button) at ($($e.X), $($e.Y))"
        $null = $btn.HandleEvent($e, $s)
    }
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Fill 1))
    $f.RenderWidget($btn, $rows[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'Mouse Diagnostics' -Child (New-PSTUITextWidget -Text "$($s.LastMouse)`nClicks=$($s.Clicks)")), $rows[1])
}
Start-PSTUIApplication -Application $app
