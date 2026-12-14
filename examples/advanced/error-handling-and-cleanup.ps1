<#
.SYNOPSIS
    Demonstrates exception handling, diagnostic logging, and guaranteed terminal restoration.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/error-handling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ ErrorCaught = 'Press t to trigger handled error, q to exit cleanly' }
$app = New-PSTUIApplication -Title 'Advanced: Error Handling' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($e.Character -eq 't') {
            try {
                throw [System.InvalidOperationException]::new('Simulated task failure handled safely')
            }
            catch {
                $s.ErrorCaught = $_.Exception.Message
                $a.Notify('Recovered Error', $_.Exception.Message, [PstuiStatusLevel]::Error, 4.0)
            }
        }
    }
} -View {
    param($f, $s)
    $f.RenderWidget((New-PSTUIPanel -Title 'Safe Error Recovery' -Child (New-PSTUIParagraph -Text "$($s.ErrorCaught)`n(PSTUI restores alt-screen & cursor even on uncaught exceptions)" -Wrap)), $f.Area)
}
Start-PSTUIApplication -Application $app
