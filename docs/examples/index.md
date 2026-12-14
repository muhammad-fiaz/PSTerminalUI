---
title: Interactive Tutorials & Recipes
description: Self-contained runnable PSTUI tutorials teaching layout composition, styling, interactive inputs, and keyboard navigation directly in PowerShell.
keywords:
  - PSTUI tutorials
  - PowerShell terminal UI recipes
  - PowerShell interactive console guide
  - self-contained PSTUI code examples
---

# Interactive Tutorials & Recipes

This guide walks through self-contained PowerShell examples you can save and execute immediately. Each recipe explains how state, event handling, layout splits, and rendering fit together without requiring external reference files.

> **Prerequisite**: Ensure PowerShell **7.4+** is installed and either `PSTUI.psd1` is present in your working folder or `PSTUI` is installed on `$env:PSModulePath`.

---

## Recipe 1: Styled Two-Pane Application

This complete script demonstrates creating styled spans, dividing the viewport horizontally into a fixed sidebar and flexible content pane, and exiting gracefully on `q` or `Escape`.

Save as `two-pane-app.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$state = @{
    Section = 'Overview'
    Items   = @('Overview', 'Architecture', 'Shortcuts')
}

$menuList = New-PSTUIList -Items $state.Items -Focused -HighlightSymbol '> ' -Block (New-PSTUIBlock -Title ' Sections ' -BorderType Rounded)
$menuList.State.Select(0)
$state.List = $menuList

$app = New-PSTUIApplication -Title 'PSTUI Recipe: Two-Pane View' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) {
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
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )

    # Split main body horizontally: 24-column navigation list + flexible content pane.
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $rows[0] -Constraints @(
        (New-PSTUIConstraint -Length 24),
        (New-PSTUIConstraint -Fill 1)
    )

    $detailText = switch ($st.Section) {
        'Overview'     { "Selected: Overview`n`nPSTUI divides terminal windows cleanly without manual pixel math." }
        'Architecture' { "Selected: Architecture`n`nWidgets render into PstuiBuffer and flush minimal ANSI diffs." }
        default        { "Selected: Shortcuts`n`nUp/Down: Switch section`nq / Esc: Quit safely" }
    }

    $heading = New-PSTUILine -Spans @(
        (New-PSTUISpan -Content ' SECTION ' -Style (New-PSTUIStyle -Foreground Black -Background Cyan -Bold)),
        (New-PSTUISpan -Content " $($st.Section)" -Style (New-PSTUIStyle -Foreground LightCyan -Bold))
    )
    $bodyText = New-PSTUIText -Content @(
        $heading,
        (New-PSTUILine -Spans @()),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content $detailText)))
    )

    $detailPanel = New-PSTUIPanel -Title ' Details ' -Child (New-PSTUIParagraph -Text $bodyText -Wrap)
    $statusBar = New-PSTUIStatus -LeftText "Active: $($st.Section)" -RightText 'Up/Down: Navigate | q: Exit' -Level Info

    $frame.RenderWidget($st.List, $cols[0])
    $frame.RenderWidget($detailPanel, $cols[1])
    $frame.RenderWidget($statusBar, $rows[1])
}

Start-PSTUIApplication -Application $app
```

### How It Works

1. **List State Management**: `New-PSTUIList` creates an internal `PstuiListState` initialized via `$menuList.State.Select(0)`. Passing `$ev` into `$st.List.HandleEvent($ev, $st)` moves the selection smoothly on `Up` and `Down`.
2. **Two-Stage Split**: `Split-PSTUILayout` reserves a 1-row footer bar before splitting the remaining interior into a 24-column sidebar and a remaining `Fill 1` right panel.
3. **Rich Typography**: `New-PSTUILine` and `New-PSTUISpan` apply distinct styles per text segment inside `New-PSTUIParagraph`.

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
│                     │ │PSTUI divides terminal windows cleanly without math.  │
╰─────────────────────╯ ╰──────────────────────────────────────────────────────╯
Active: Overview                                    Up/Down: Navigate | q: Exit
```

---

## Recipe 2: Validated Interactive Form with Focus Navigation

This standalone script demonstrates combining two input controls (`TextInput` and `Checkbox`) with a submit `Button`, wired together through `$application.Focus.SetFocusOrder(...)` so `Tab` and `Shift+Tab` move seamlessly between controls.

Save as `validated-form.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$nameInput = New-PSTUIInput -Id 'name' -Placeholder 'At least 3 characters...' -Block (New-PSTUIBlock -Title 'Operator Name') -Validator {
    param($val)
    if ($val.Trim().Length -lt 3) { 'Name must be at least 3 characters' } else { $null }
}
$confirmBox = New-PSTUICheckbox -Id 'confirm' -Label 'Confirm configuration changes' -Checked
$submitBtn = New-PSTUIButton -Id 'submit' -Label 'Save Settings'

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

$app = New-PSTUIApplication -Title 'PSTUI Recipe: Validated Form' -State $state -OnStart {
    param($st, $application)
    $application.Focus.SetFocusOrder(@('name', 'confirm', 'submit'))
} -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent] -and $ev.Key -eq [PstuiKey]::Escape) {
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
    $rows = Split-PSTUILayout -Direction Vertical -Margin (New-PSTUIMargin -Uniform 1) -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Length 2),
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Length 1)
    )
    for ($i = 0; $i -lt $st.Controls.Length; $i++) {
        $st.Controls[$i].Focused = $application.Focus.IsFocused($st.Controls[$i].Id)
        $frame.RenderWidget($st.Controls[$i], $rows[$i])
    }
    $frame.RenderWidget((New-PSTUIStatus -LeftText "Focus: $($application.Focus.FocusedId)" -RightText $st.Message -Level Info), $rows[3])
}

Start-PSTUIApplication -Application $app
```

### Interactive Behavior

- **`Tab` / `Shift+Tab`**: Handled automatically by `PstuiApplication` using `FocusManager` unless your `Update` block marks `$ev.Handled = $true`.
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
