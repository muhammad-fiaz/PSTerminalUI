<#
.SYNOPSIS
    Interactive Task Manager application supporting creating, toggling, and deleting tasks.
.DESCRIPTION
    Combines TextInput, List, Button, FocusManager, KeyMap shortcuts, and State synchronization.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$tasks = [System.Collections.Generic.List[hashtable]]@(
    @{ Title = 'Review PSTerminalUI rendering tests'; Done = $true },
    @{ Title = 'Benchmark layout solver cache'; Done = $false },
    @{ Title = 'Build custom dashboard view'; Done = $false }
)
$taskInput = New-PSTerminalUIInput -Id 'taskInput' -Placeholder 'New task title + Enter...' -Block (New-PSTerminalUIBlock -Title 'Add Task')
$taskList = New-PSTerminalUIList -Id 'taskList' -Items @() -HighlightSymbol '▶ ' -Block (New-PSTerminalUIBlock -Title 'Tasks (Space: Toggle | Del: Delete | Tab: Switch)')
$taskList.State.Select(0)

$state = @{
    Tasks     = $tasks
    TaskList  = $taskList
    TaskInput = $taskInput
    Status    = 'Tab switches between Add Task and Task List'
}

$syncItems = {
    param($st)
    $st.TaskList.Items.Clear()
    foreach ($t in $st.Tasks) {
        $mark = if ($t.Done) { '[x]' } else { '[ ]' }
        $st.TaskList.Items.Add([PsterminalUiListItem]::new("$mark $($t.Title)"))
    }
    if ($st.Tasks.Count -eq 0) { $st.TaskList.State.Select($null) }
    elseif ($null -eq $st.TaskList.State.Selected -or $st.TaskList.State.Selected -ge $st.Tasks.Count) {
        $st.TaskList.State.Select([Math]::Max(0, $st.Tasks.Count - 1))
    }
}
& $syncItems $state

$taskInput.OnSubmit = {
    param($val, $w, $ctx)
    if (-not [string]::IsNullOrWhiteSpace($val)) {
        $ctx.Tasks.Add(@{ Title = $val.Trim(); Done = $false })
        $w.State.Text = ''
        $w.State.CursorIndex = 0
        & $syncItems $ctx
        $ctx.Status = "Added task '$val'"
    }
}

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Task Manager' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('taskList', 'taskInput'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }

    if ($a.Focus.IsFocused('taskList')) {
        if ($e -is [PsterminalUiKeyEvent] -and $null -ne $s.TaskList.State.Selected) {
            $sel = [int]$s.TaskList.State.Selected
            if ($e.Key -eq [PsterminalUiKey]::Space -and $sel -lt $s.Tasks.Count) {
                $s.Tasks[$sel].Done = -not $s.Tasks[$sel].Done
                & $syncItems $s
                $e.Handled = $true; return
            }
            if ($e.Key -eq [PsterminalUiKey]::Delete -and $sel -lt $s.Tasks.Count) {
                $s.Tasks.RemoveAt($sel)
                & $syncItems $s
                $e.Handled = $true; return
            }
            if ($e.Character -eq 'q') { return 'Quit' }
        }
        $s.TaskList.Focused = $true
        $null = $s.TaskList.HandleEvent($e, $s)
    }
    else {
        $s.TaskInput.Focused = $true
        $null = $s.TaskInput.HandleEvent($e, $s)
    }
} -View {
    param($f, $s, $a)
    $s.TaskList.Focused = $a.Focus.IsFocused('taskList')
    $s.TaskInput.Focused = $a.Focus.IsFocused('taskInput')
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $f.RenderWidget($s.TaskInput, $rows[0])
    $f.RenderWidget($s.TaskList, $rows[1])
    $doneCount = @($s.Tasks | Where-Object { $_.Done }).Count
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "$doneCount/$($s.Tasks.Count) completed" -RightText "$($s.Status) | Esc: Quit"), $rows[2])
}
Start-PSTerminalUIApplication -Application $app
