<#
.SYNOPSIS
    Demonstrates accurate grapheme width calculation, CJK characters, combining marks, and clipping.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/unicode
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'Advanced: Unicode & Wide Characters' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $samples = @('Hello', '日本語テスト', "Cafe`u{0301}", "`u{2764}`u{FE0F} PSTUI")
    $lines = foreach ($s in $samples) {
        $w = Get-PSTUIStringWidth -Text $s
        New-PSTUILine -Spans @(
            (New-PSTUISpan -Content ("Width={0,-2} | " -f $w) -Style (New-PSTUIStyle -Foreground Cyan -Bold)),
            (New-PSTUISpan -Content $s)
        )
    }
    $f.RenderWidget((New-PSTUIParagraph -Text (New-PSTUIText -Content $lines) -Wrap -Block (New-PSTUIBlock -Title ' Grapheme & Column Width (q exits) ')), $f.Area)
}
Start-PSTUIApplication -Application $app
