<#
.SYNOPSIS
    Demonstrates accurate grapheme width calculation, CJK characters, combining marks, and clipping.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/unicode
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'Advanced: Unicode & Wide Characters' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $samples = @('Hello', '日本語テスト', "Cafe`u{0301}", "`u{2764}`u{FE0F} PSTerminalUI")
    $lines = foreach ($s in $samples) {
        $w = Get-PSTerminalUIStringWidth -Text $s
        New-PSTerminalUILine -Spans @(
            (New-PSTerminalUISpan -Content ("Width={0,-2} | " -f $w) -Style (New-PSTerminalUIStyle -Foreground Cyan -Bold)),
            (New-PSTerminalUISpan -Content $s)
        )
    }
    $f.RenderWidget((New-PSTerminalUIParagraph -Text (New-PSTerminalUIText -Content $lines) -Wrap -Block (New-PSTerminalUIBlock -Title ' Grapheme & Column Width (q exits) ')), $f.Area)
}
Start-PSTerminalUIApplication -Application $app
