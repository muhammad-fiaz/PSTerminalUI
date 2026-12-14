<#
.SYNOPSIS
    Unidirectional Model / Update / View application state architecture without globals.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/state-management
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$model = @{ Count = 0; Step = 1 }
$app = New-PSTUIApplication -Title 'Interaction: Application State' -Backend $Backend -MaxFrames $MaxFrames -State $model -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent]) {
        switch ($ev.Character) {
            'q' { return 'Quit' }
            '+' { $st.Count += $st.Step }
            '-' { $st.Count -= $st.Step }
            'r' { $st.Count = 0 }
        }
    }
} -View {
    param($f, $st)
    $panel = New-PSTUIPanel -Title 'Counter State' -Child (New-PSTUIParagraph -Text "Value: $($st.Count)`nKeys: (+) increment | (-) decrement | (r) reset | (q) quit" -Alignment Center -Wrap)
    $f.RenderWidget($panel, $f.Area)
}
Start-PSTUIApplication -Application $app
