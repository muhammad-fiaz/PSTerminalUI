---
title: Interactive Widgets
description: Complete guide to form inputs, buttons, selectors, lists, tables, tabs, and menus in PSTerminalUI with working PowerShell examples.
keywords:
  - New-PSTerminalUIButton New-PSTerminalUIInput
  - New-PSTerminalUITextArea New-PSTerminalUITable
  - New-PSTerminalUIList New-PSTerminalUIMenu
  - New-PSTerminalUICheckbox Dropdown Tabs
---

# Interactive Widgets

Interactive widgets handle keyboard and SGR mouse events through `[bool] HandleEvent([PsterminalUiEvent]$event, [object]$context)`, mutating internal or shared state and firing optional event callbacks cleanly.

## Complete Interactive Controls Script

Save as `interactive-controls.ps1` and run with `pwsh -NoProfile -File .\interactive-controls.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$tabs = New-PSTerminalUITabs -Titles @('Table View', 'Editor & Select') -Focused -Block (New-PSTerminalUIBlock -Title ' Switch Tabs (Left/Right) ')
$table = New-PSTerminalUITable -Header @('Component', 'State') -Rows @(
    @('Input Box', 'Ready'),
    @('Checkbox', 'Enabled'),
    @('Dropdown', 'Collapsed')
) -Widths @(
    (New-PSTerminalUIConstraint -Fill 1),
    (New-PSTerminalUIConstraint -Length 14)
) -Focused -HighlightSymbol '> ' -Block (New-PSTerminalUIBlock -Title ' Controls Table (Up/Down) ')
$table.State.Select(0)

$radio = New-PSTerminalUIRadio -Options @('Standard', 'Strict', 'Verbose') -Orientation Horizontal -Focused -Block (New-PSTerminalUIBlock -Title ' Mode ')
$select = New-PSTerminalUISelect -Options @('Windows', 'Linux', 'macOS') -Focused

$app = New-PSTerminalUIApplication -Title 'Interactive Widgets Demo' -State @{ Tabs = $tabs } -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PsterminalUiKey]::Left -or $ev.Key -eq [PsterminalUiKey]::Right) {
            if ($tabs.HandleEvent($ev, $st)) { return }
        }
        if ($tabs.SelectedIndex -eq 0) { $null = $table.HandleEvent($ev, $st) }
        else { $null = $radio.HandleEvent($ev, $st); $null = $select.HandleEvent($ev, $st) }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $frame.RenderWidget($tabs, $rows[0])

    if ($tabs.SelectedIndex -eq 0) {
        $frame.RenderWidget($table, $rows[1])
    }
    else {
        $sub = Split-PSTerminalUILayout -Direction Vertical -Area $rows[1] -Constraints @(
            (New-PSTerminalUIConstraint -Length 4),
            (New-PSTerminalUIConstraint -Fill 1)
        )
        $frame.RenderWidget($radio, $sub[0])
        $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Select Target OS (Space)' -Child $select), $sub[1])
    }
    $frame.RenderWidget((New-PSTerminalUIStatus -LeftText "Active Tab: $($tabs.SelectedIndex)" -RightText 'Left/Right: Tab | q: Exit'), $rows[2])
}

Start-PSTerminalUIApplication -Application $app
```

## Widget Summary

- **`Button` (`New-PSTerminalUIButton`)**: Triggers `-OnClick` via `Enter`, `Space`, or left mouse click.
- **`TextInput` (`New-PSTerminalUIInput`)**: Single-line editor with cursor tracking, `-Placeholder`, secret `-MaskChar`, `-Validator`, `-OnChange`, and `-OnSubmit`.
- **`TextArea` (`New-PSTerminalUITextArea`)**: Multi-line editor supporting optional `-ShowLineNumbers` and newline editing.
- **`Checkbox` & `RadioGroup` (`New-PSTerminalUICheckbox`, `New-PSTerminalUIRadio`)**: Boolean toggle and single-choice option selectors.
- **`Select` & `Dropdown` (`New-PSTerminalUISelect`, `New-PSTerminalUIDropdown`)**: Inline cycler (`< Option >`) and expandable floating option selector.
- **`List` & `Table` (`New-PSTerminalUIList`, `New-PSTerminalUITable`)**: Scrollable collections backed by `PsterminalUiListState` and `PsterminalUiTableState`.
- **`Tabs` & `Menu` (`New-PSTerminalUITabs`, `New-PSTerminalUIMenu`)**: Horizontal tab switcher and shortcut-annotated action menus supporting separators and disabled entries.

- Related: [Focus Management](/guide/focus) · [Keyboard Events](/guide/keyboard)
