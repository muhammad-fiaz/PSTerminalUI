---
title: Interactive Tutorials & Recipes
description: Self-contained runnable PSTerminalUI tutorials teaching layout composition, styling, interactive inputs, and keyboard navigation directly in PowerShell.
keywords:
  - PSTerminalUI tutorials
  - PowerShell terminal UI recipes
  - PowerShell interactive console guide
  - self-contained PSTerminalUI code examples
---

# Interactive Tutorials & Recipes

This guide walks through self-contained PowerShell examples you can save and execute immediately. Each recipe explains how state, event handling, layout splits, and rendering fit together without requiring external reference files.

> **Prerequisite**: Ensure PowerShell **7.4+** is installed and either `PSTerminalUI.psd1` is present in your working folder or `PSTerminalUI` is installed on `$env:PSModulePath`.

---

## Recipe 1: Styled Two-Pane Application

This complete script demonstrates creating styled spans, dividing the viewport horizontally into a fixed sidebar and flexible content pane, and exiting gracefully on `q` or `Escape`.

Save as `two-pane-app.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$state = @{
    Section = 'Overview'
    Items   = @('Overview', 'Architecture', 'Shortcuts')
}

$menuList = New-PSTerminalUIList -Items $state.Items -Focused -HighlightSymbol '> ' -Block (New-PSTerminalUIBlock -Title ' Sections ' -BorderType Rounded)
$menuList.State.Select(0)
$state.List = $menuList

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI Recipe: Two-Pane View' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) {
            return 'Quit'
        }
        if ($st.List.HandleEvent($ev, $st)) {
            $idx = [int]$st.List.State.Selected
            $st.Section = $st.Items[$idx]
        }
    }
} -View {
    param($frame, $st, $application)
    # Split vertically to reserve 1 bottom status line across the whole screen.
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )

    # Split main body horizontally: 24-column navigation list + flexible content pane.
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $rows[0] -Constraints @(
        (New-PSTerminalUIConstraint -Length 24),
        (New-PSTerminalUIConstraint -Fill 1)
    )

    $detailText = switch ($st.Section) {
        'Overview'     { "Selected: Overview`n`nPSTerminalUI divides terminal windows cleanly without manual pixel math." }
        'Architecture' { "Selected: Architecture`n`nWidgets render into PsterminalUiBuffer and flush minimal ANSI diffs." }
        default        { "Selected: Shortcuts`n`nUp/Down: Switch section`nq / Esc: Quit safely" }
    }

    $heading = New-PSTerminalUILine -Spans @(
        (New-PSTerminalUISpan -Content ' SECTION ' -Style (New-PSTerminalUIStyle -Foreground Black -Background Cyan -Bold)),
        (New-PSTerminalUISpan -Content " $($st.Section)" -Style (New-PSTerminalUIStyle -Foreground LightCyan -Bold))
    )
    $bodyText = New-PSTerminalUIText -Content @(
        $heading,
        (New-PSTerminalUILine -Spans @()),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content $detailText)))
    )

    $detailPanel = New-PSTerminalUIPanel -Title ' Details ' -Child (New-PSTerminalUIParagraph -Text $bodyText -Wrap)
    $statusBar = New-PSTerminalUIStatus -LeftText "Active: $($st.Section)" -RightText 'Up/Down: Navigate | q: Exit' -Level Info

    $frame.RenderWidget($st.List, $cols[0])
    $frame.RenderWidget($detailPanel, $cols[1])
    $frame.RenderWidget($statusBar, $rows[1])
}

Start-PSTerminalUIApplication -Application $app
```

### How It Works

1. **List State Management**: `New-PSTerminalUIList` creates an internal `PsterminalUiListState` initialized via `$menuList.State.Select(0)`. Passing `$ev` into `$st.List.HandleEvent($ev, $st)` moves the selection smoothly on `Up` and `Down`.
2. **Two-Stage Split**: `Split-PSTerminalUILayout` reserves a 1-row footer bar before splitting the remaining interior into a 24-column sidebar and a remaining `Fill 1` right panel.
3. **Rich Typography**: `New-PSTerminalUILine` and `New-PSTerminalUISpan` apply distinct styles per text segment inside `New-PSTerminalUIParagraph`.

### Execution & Illustrative Interface

Run interactively:

```powershell
pwsh -NoProfile -File .\two-pane-app.ps1
```

Illustrative terminal screen on an 80x10 window:

```text
╭ Sections ───────────╮ ╭ Details ─────────────────────────────────────────────╮
│> Overview           │ │ SECTION  Overview                                    │
│  Architecture       │ │                                                      │
│  Shortcuts          │ │Selected: Overview                                    │
│                     │ │PSTerminalUI divides terminal windows cleanly without math.  │
╰─────────────────────╯ ╰──────────────────────────────────────────────────────╯
Active: Overview                                    Up/Down: Navigate | q: Exit
```

---

## Recipe 2: Validated Interactive Form with Focus Navigation

This standalone script demonstrates combining two input controls (`TextInput` and `Checkbox`) with a submit `Button`, wired together through `$application.Focus.SetFocusOrder(...)` so `Tab` and `Shift+Tab` move seamlessly between controls.

Save as `validated-form.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$nameInput = New-PSTerminalUIInput -Id 'name' -Placeholder 'At least 3 characters...' -Block (New-PSTerminalUIBlock -Title 'Operator Name') -Validator {
    param($val)
    if ($val.Trim().Length -lt 3) { 'Name must be at least 3 characters' } else { $null }
}
$confirmBox = New-PSTerminalUICheckbox -Id 'confirm' -Label 'Confirm configuration changes' -Checked
$submitBtn = New-PSTerminalUIButton -Id 'submit' -Label 'Save Settings'

$state = @{
    Controls = @($nameInput, $confirmBox, $submitBtn)
    Message  = 'Use Tab to move focus, Enter to submit, Esc to quit'
}

$submitBtn.OnClick = {
    if ([string]::IsNullOrEmpty($nameInput.State.ValidationError) -and $nameInput.State.Text.Trim().Length -ge 3) {
        $state.Message = "Saved '$($nameInput.State.Text)' (Confirm=$($confirmBox.Checked))"
    }
    else {
        $state.Message = 'Fix validation errors before saving.'
    }
}

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI Recipe: Validated Form' -State $state -OnStart {
    param($st, $application)
    $application.Focus.SetFocusOrder(@('name', 'confirm', 'submit'))
} -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent] -and $ev.Key -eq [PsterminalUiKey]::Escape) {
        return 'Quit'
    }
    foreach ($ctrl in $st.Controls) {
        $ctrl.Focused = $application.Focus.IsFocused($ctrl.Id)
        if ($ctrl.Focused -and $ctrl.HandleEvent($ev, $st)) {
            $ev.Handled = $true
            break
        }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Margin (New-PSTerminalUIMargin -Uniform 1) -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Length 2),
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Length 1)
    )
    for ($i = 0; $i -lt $st.Controls.Length; $i++) {
        $st.Controls[$i].Focused = $application.Focus.IsFocused($st.Controls[$i].Id)
        $frame.RenderWidget($st.Controls[$i], $rows[$i])
    }
    $frame.RenderWidget((New-PSTerminalUIStatus -LeftText "Focus: $($application.Focus.FocusedId)" -RightText $st.Message -Level Info), $rows[3])
}

Start-PSTerminalUIApplication -Application $app
```

### Interactive Behavior

- **`Tab` / `Shift+Tab`**: Handled automatically by `PsterminalUiApplication` using `FocusManager` unless your `Update` block marks `$ev.Handled = $true`.
- **Typing inside `Operator Name`**: Updates `$nameInput.State.Text` and re-runs `-Validator`, coloring the input border red if validation fails.
- **Pressing `Space` on Checkbox / `Enter` on Button**: Toggles state or evaluates `OnClick` and updates the status footer.

---

## Related Tutorials

- [System & Process Monitors](/examples/applications)
- [Interactive Task Manager](/examples/task-manager)
- [Interactive File Browser](/examples/file-browser)
- [Grid Calculator App](/examples/calculator)
- [Tabbed Developer Dashboard](/examples/developer-dashboard)

> Downloadable versions of these and additional widget scripts are also maintained independently under the repository's `examples/` directory.
