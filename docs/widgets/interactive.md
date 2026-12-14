---
title: Interactive Widgets
description: Complete guide to form inputs, buttons, selectors, lists, tables, tabs, and menus in PSTUI with working PowerShell examples.
keywords:
  - New-PSTUIButton New-PSTUIInput
  - New-PSTUITextArea New-PSTUITable
  - New-PSTUIList New-PSTUIMenu
  - New-PSTUICheckbox Dropdown Tabs
---

# Interactive Widgets

Interactive widgets handle keyboard and SGR mouse events through `[bool] HandleEvent([PstuiEvent]$event, [object]$context)`, mutating internal or shared state and firing optional event callbacks cleanly.

## Complete Interactive Controls Script

Save as `interactive-controls.ps1` and run with `pwsh -NoProfile -File .\interactive-controls.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$tabs = New-PSTUITabs -Titles @('Table View', 'Editor & Select') -Focused -Block (New-PSTUIBlock -Title ' Switch Tabs (Left/Right) ')
$table = New-PSTUITable -Header @('Component', 'State') -Rows @(
    @('Input Box', 'Ready'),
    @('Checkbox', 'Enabled'),
    @('Dropdown', 'Collapsed')
) -Widths @(
    (New-PSTUIConstraint -Fill 1),
    (New-PSTUIConstraint -Length 14)
) -Focused -HighlightSymbol '> ' -Block (New-PSTUIBlock -Title ' Controls Table (Up/Down) ')
$table.State.Select(0)

$radio = New-PSTUIRadio -Options @('Standard', 'Strict', 'Verbose') -Orientation Horizontal -Focused -Block (New-PSTUIBlock -Title ' Mode ')
$select = New-PSTUISelect -Options @('Windows', 'Linux', 'macOS') -Focused

$app = New-PSTUIApplication -Title 'Interactive Widgets Demo' -State @{ Tabs = $tabs } -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PstuiKey]::Left -or $ev.Key -eq [PstuiKey]::Right) {
            if ($tabs.HandleEvent($ev, $st)) { return }
        }
        if ($tabs.SelectedIndex -eq 0) { $null = $table.HandleEvent($ev, $st) }
        else { $null = $radio.HandleEvent($ev, $st); $null = $select.HandleEvent($ev, $st) }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $frame.RenderWidget($tabs, $rows[0])

    if ($tabs.SelectedIndex -eq 0) {
        $frame.RenderWidget($table, $rows[1])
    }
    else {
        $sub = Split-PSTUILayout -Direction Vertical -Area $rows[1] -Constraints @(
            (New-PSTUIConstraint -Length 4),
            (New-PSTUIConstraint -Fill 1)
        )
        $frame.RenderWidget($radio, $sub[0])
        $frame.RenderWidget((New-PSTUIPanel -Title 'Select Target OS (Space)' -Child $select), $sub[1])
    }
    $frame.RenderWidget((New-PSTUIStatus -LeftText "Active Tab: $($tabs.SelectedIndex)" -RightText 'Left/Right: Tab | q: Exit'), $rows[2])
}

Start-PSTUIApplication -Application $app
```

## Widget Summary

- **`Button` (`New-PSTUIButton`)**: Triggers `-OnClick` via `Enter`, `Space`, or left mouse click.
- **`TextInput` (`New-PSTUIInput`)**: Single-line editor with cursor tracking, `-Placeholder`, secret `-MaskChar`, `-Validator`, `-OnChange`, and `-OnSubmit`.
- **`TextArea` (`New-PSTUITextArea`)**: Multi-line editor supporting optional `-ShowLineNumbers` and newline editing.
- **`Checkbox` & `RadioGroup` (`New-PSTUICheckbox`, `New-PSTUIRadio`)**: Boolean toggle and single-choice option selectors.
- **`Select` & `Dropdown` (`New-PSTUISelect`, `New-PSTUIDropdown`)**: Inline cycler (`< Option >`) and expandable floating option selector.
- **`List` & `Table` (`New-PSTUIList`, `New-PSTUITable`)**: Scrollable collections backed by `PstuiListState` and `PstuiTableState`.
- **`Tabs` & `Menu` (`New-PSTUITabs`, `New-PSTUIMenu`)**: Horizontal tab switcher and shortcut-annotated action menus supporting separators and disabled entries.

- Related: [Focus Management](/guide/focus) · [Keyboard Events](/guide/keyboard)
