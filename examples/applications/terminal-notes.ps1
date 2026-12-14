<#
.SYNOPSIS
    Split-pane Terminal Notes scratchpad combining List selector and multiline TextArea.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$notes = [System.Collections.Generic.List[hashtable]]@(
    @{ Title = 'Architecture Notes'; Body = "Cell buffer diff minimizes VT writes.`nConstraints scale across terminal sizes." },
    @{ Title = 'Release Checklist'; Body = "Verify Pester tests.`nRun PSScriptAnalyzer.`nBuild VitePress docs." }
)
$noteList = New-PSTUIList -Id 'noteList' -Items ($notes | ForEach-Object { $_.Title }) -HighlightSymbol '▶ ' -Block (New-PSTUIBlock -Title 'Notes (Tab: Edit)')
$noteList.State.Select(0)
$editor = New-PSTUITextArea -Id 'noteBody' -Text $notes[0].Body -ShowLineNumbers -Block (New-PSTUIBlock -Title 'Note Editor (Esc: Quit)')
$state = @{ Notes = $notes; List = $noteList; Editor = $editor; CurrentIdx = 0 }

$app = New-PSTUIApplication -Title 'PSTUI - Terminal Notes' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('noteList', 'noteBody'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent] -and $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
    if ($a.Focus.IsFocused('noteList')) {
        $s.List.Focused = $true
        $null = $s.List.HandleEvent($e, $s)
        if ($null -ne $s.List.State.Selected -and [int]$s.List.State.Selected -ne $s.CurrentIdx) {
            $s.Notes[$s.CurrentIdx].Body = $s.Editor.GetText()
            $s.CurrentIdx = [int]$s.List.State.Selected
            $s.Editor.State = [PstuiTextAreaState]::new($s.Notes[$s.CurrentIdx].Body)
        }
    }
    else {
        $s.Editor.Focused = $true
        $null = $s.Editor.HandleEvent($e, $s)
        $s.Notes[$s.CurrentIdx].Body = $s.Editor.GetText()
    }
} -View {
    param($f, $s, $a)
    $s.List.Focused = $a.Focus.IsFocused('noteList')
    $s.Editor.Focused = $a.Focus.IsFocused('noteBody')
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 28), (New-PSTUIConstraint -Fill 1))
    $f.RenderWidget($s.List, $cols[0])
    $f.RenderWidget($s.Editor, $cols[1])
}
Start-PSTUIApplication -Application $app
