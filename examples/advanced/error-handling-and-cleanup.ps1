<#
.SYNOPSIS
    Demonstrates exception handling, diagnostic logging, and guaranteed terminal restoration.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/error-handling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ ErrorCaught = 'Press t to trigger handled error, q to exit cleanly' }
$app = New-PSTerminalUIApplication -Title 'Advanced: Error Handling' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($e.Character -eq 't') {
            try {
                throw [System.InvalidOperationException]::new('Simulated task failure handled safely')
            }
            catch {
                $s.ErrorCaught = $_.Exception.Message
                $a.Notify('Recovered Error', $_.Exception.Message, [PsterminalUiStatusLevel]::Error, 4.0)
            }
        }
    }
} -View {
    param($f, $s)
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Safe Error Recovery' -Child (New-PSTerminalUIParagraph -Text "$($s.ErrorCaught)`n(PSTerminalUI restores alt-screen & cursor even on uncaught exceptions)" -Wrap)), $f.Area)
}
Start-PSTerminalUIApplication -Application $app
