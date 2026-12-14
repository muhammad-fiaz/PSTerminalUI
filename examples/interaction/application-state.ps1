<#
.SYNOPSIS
    Unidirectional Model / Update / View application state architecture without globals.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/state-management
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$model = @{ Count = 0; Step = 1 }
$app = New-PSTerminalUIApplication -Title 'Interaction: Application State' -Backend $Backend -MaxFrames $MaxFrames -State $model -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent]) {
        switch ($ev.Character) {
            'q' { return 'Quit' }
            '+' { $st.Count += $st.Step }
            '-' { $st.Count -= $st.Step }
            'r' { $st.Count = 0 }
        }
    }
} -View {
    param($f, $st)
    $panel = New-PSTerminalUIPanel -Title 'Counter State' -Child (New-PSTerminalUIParagraph -Text "Value: $($st.Count)`nKeys: (+) increment | (-) decrement | (r) reset | (q) quit" -Alignment Center -Wrap)
    $f.RenderWidget($panel, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
