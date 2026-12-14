---
title: Interactive Task Manager Tutorial
description: Build a complete stateful PowerShell task manager TUI featuring text entry, list scrolling, task completion toggling, and deletion.
keywords:
  - PowerShell task manager TUI
  - New-PSTerminalUIInput List tutorial
  - PSTerminalUI FocusManager example
  - stateful PowerShell TUI app
---

# Building an Interactive Task Manager

This tutorial constructs an interactive multi-control task manager using `New-PSTerminalUIInput`, `New-PSTerminalUIList`, focus switching via `PsterminalUiFocusManager`, and stateful task synchronization.

## Features Implemented

- **Add Tasks**: Type inside the bordered `TextInput` and press `Enter` to append to your task list.
- **Toggle Complete**: Focus the task list via `Tab` and press `Space` to switch `[ ]` / `[x]`.
- **Delete Tasks**: Press `Delete` on the selected row cleanly.
- **Safe Keyboard Exit**: Press `Escape` from either widget (or `q` while in the task list) to exit and restore terminal settings.

## Complete Runnable Implementation

Save as `task-manager.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$tasks = [System.Collections.Generic.List[hashtable]]@(
    @{ Title = 'Audit terminal capability matrix'; Done = $true },
    @{ Title = 'Review responsive breakpoint logic'; Done = $false },
    @{ Title = 'Document custom widget extension API'; Done = $false }
)

$taskInput = New-PSTerminalUIInput -Id 'taskInput' -Placeholder 'New task title + Enter...' -Block (New-PSTerminalUIBlock -Title 'Add Task')
$taskList = New-PSTerminalUIList -Id 'taskList' -Items @() -HighlightSymbol '▶ ' -Block (New-PSTerminalUIBlock -Title 'Tasks (Space: Toggle | Del: Remove | Tab: Focus)')
$taskList.State.Select(0)

$state = @{
    Tasks     = $tasks
    TaskList  = $taskList
    TaskInput = $taskInput
    Status    = 'Tab switches focus between Task List and Add Input'
}

# Keep PsterminalUiList.Items synchronized with the underlying hashtable collection
$syncListItems = {
    param($st)
    $st.TaskList.Items.Clear()
    foreach ($task in $st.Tasks) {
        $badge = if ($task.Done) { '[x]' } else { '[ ]' }
        $st.TaskList.Items.Add([PsterminalUiListItem]::new("$badge $($task.Title)"))
    }
    if ($st.Tasks.Count -eq 0) {
        $st.TaskList.State.Select($null)
    }
    elseif ($null -eq $st.TaskList.State.Selected -or $st.TaskList.State.Selected -ge $st.Tasks.Count) {
        $st.TaskList.State.Select([Math]::Max(0, $st.Tasks.Count - 1))
    }
}
& $syncListItems $state

$taskInput.OnSubmit = {
    param($value, $widget, $ctx)
    if (-not [string]::IsNullOrWhiteSpace($value)) {
        $ctx.Tasks.Add(@{ Title = $value.Trim(); Done = $false })
        $widget.State.Text = ''
        $widget.State.CursorIndex = 0
        & $syncListItems $ctx
        $ctx.Status = "Added '$($value.Trim())'"
    }
}

$app = New-PSTerminalUIApplication -Title 'Task Manager' -State $state -OnStart {
    param($st, $application)
    $application.Focus.SetFocusOrder(@('taskList', 'taskInput'))
} -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent] -and $ev.Key -eq [PsterminalUiKey]::Escape) {
        return 'Quit'
    }

    if ($application.Focus.IsFocused('taskList')) {
        if ($ev -is [PsterminalUiKeyEvent] -and $null -ne $st.TaskList.State.Selected) {
            $sel = [int]$st.TaskList.State.Selected
            if ($ev.Key -eq [PsterminalUiKey]::Space -and $sel -lt $st.Tasks.Count) {
                $st.Tasks[$sel].Done = -not $st.Tasks[$sel].Done
                & $syncListItems $st
                $ev.Handled = $true
                return
            }
            if ($ev.Key -eq [PsterminalUiKey]::Delete -and $sel -lt $st.Tasks.Count) {
                $st.Tasks.RemoveAt($sel)
                & $syncListItems $st
                $ev.Handled = $true
                return
            }
            if ($ev.Character -eq 'q') { return 'Quit' }
        }
        $st.TaskList.Focused = $true
        $null = $st.TaskList.HandleEvent($ev, $st)
    }
    else {
        $st.TaskInput.Focused = $true
        $null = $st.TaskInput.HandleEvent($ev, $st)
    }
} -View {
    param($frame, $st, $application)
    $st.TaskList.Focused = $application.Focus.IsFocused('taskList')
    $st.TaskInput.Focused = $application.Focus.IsFocused('taskInput')

    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $frame.RenderWidget($st.TaskInput, $rows[0])
    $frame.RenderWidget($st.TaskList, $rows[1])

    $completed = @($st.Tasks | Where-Object { $_.Done }).Count
    $footer = New-PSTerminalUIStatus -LeftText "$completed/$($st.Tasks.Count) completed" -RightText "$($st.Status) | Esc: Quit"
    $frame.RenderWidget($footer, $rows[2])
}

Start-PSTerminalUIApplication -Application $app
```

## Step-by-Step Breakdown

1. Notice how we pass `q` inside `if ($application.Focus.IsFocused('taskList'))`: when the user is typing inside `$taskInput`, pressing `q` types the letter `q` instead of closing the app prematurely.
2. Synchronizing `PsterminalUiListState.Selected` cleanly inside `$syncListItems` handles deleting the final list item without an out-of-range selection exception.

## Running & Illustrative Screen

```powershell
pwsh -NoProfile -File .\task-manager.ps1
```

Illustrative screen on a 76x11 terminal:

```text
╭Add Task──────────────────────────────────────────────────────────────────╮
│New task title + Enter...                                                 │
╰──────────────────────────────────────────────────────────────────────────╯
╭Tasks (Space: Toggle | Del: Remove | Tab: Focus)──────────────────────────╮
│  [x] Audit terminal capability matrix                                    │
│▶ [ ] Review responsive breakpoint logic                                  │
│  [ ] Document custom widget extension API                                │
╰──────────────────────────────────────────────────────────────────────────╯
1/3 completed              Tab switches focus between Task List and Add Input
```

- Next: [Interactive File Browser](/examples/file-browser)
