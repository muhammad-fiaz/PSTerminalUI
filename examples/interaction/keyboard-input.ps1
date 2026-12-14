<#
.SYNOPSIS
    Captures keyboard events, key modifiers (Shift/Alt/Ctrl), and global KeyMap shortcuts.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/input
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{ LastKey = 'Press any key (or Ctrl+K shortcut, Esc to quit)'; History = [System.Collections.Generic.List[string]]::new() }
$app = New-PSTUIApplication -Title 'Interaction: Keyboard Input' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.KeyMap.Bind('Ctrl+K', 'Clear History', { param($st) $st.History.Clear(); $st.LastKey = 'Cleared via Ctrl+K' })
} -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent]) {
        if ($e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        $desc = "Key=$($e.Key) Char='$($e.Character)' Mods=$($e.Modifiers)"
        $s.LastKey = $desc
        $s.History.Insert(0, $desc)
        if ($s.History.Count -gt 8) { $s.History.RemoveAt(8) }
    }
} -View {
    param($f, $s)
    $text = "$($s.LastKey)`n`nRecent Events:`n" + ($s.History -join "`n")
    $f.RenderWidget((New-PSTUIParagraph -Text $text -Wrap -Block (New-PSTUIBlock -Title ' Keyboard Event Inspector (Ctrl+K clear | Esc exit) ')), $f.Area)
}
Start-PSTUIApplication -Application $app
