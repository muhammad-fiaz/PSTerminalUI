<#
.SYNOPSIS
    Captures keyboard events, key modifiers (Shift/Alt/Ctrl), and global KeyMap shortcuts.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/input
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ LastKey = 'Press any key (or Ctrl+K shortcut, Esc to quit)'; History = [System.Collections.Generic.List[string]]::new() }
$app = New-PSTerminalUIApplication -Title 'Interaction: Keyboard Input' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.KeyMap.Bind('Ctrl+K', 'Clear History', { param($st) $st.History.Clear(); $st.LastKey = 'Cleared via Ctrl+K' })
} -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        $desc = "Key=$($e.Key) Char='$($e.Character)' Mods=$($e.Modifiers)"
        $s.LastKey = $desc
        $s.History.Insert(0, $desc)
        if ($s.History.Count -gt 8) { $s.History.RemoveAt(8) }
    }
} -View {
    param($f, $s)
    $text = "$($s.LastKey)`n`nRecent Events:`n" + ($s.History -join "`n")
    $f.RenderWidget((New-PSTerminalUIParagraph -Text $text -Wrap -Block (New-PSTerminalUIBlock -Title ' Keyboard Event Inspector (Ctrl+K clear | Esc exit) ')), $f.Area)
}
Start-PSTerminalUIApplication -Application $app
