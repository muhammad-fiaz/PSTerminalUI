---
title: Focus Management
description: Focus rings, Tab/Shift+Tab traversal, programmatic focus selection, and modal focus trapping via PsterminalUiFocusManager.
keywords:
  - PsterminalUiFocusManager
  - Tab focus navigation
  - modal focus trap
  - accessible terminal focus
---

# Focus Management

`PsterminalUiFocusManager` maintains an ordered list of focusable component IDs and handles `Tab` / `Shift+Tab` (`BackTab`) transitions automatically.

## Configuring Focus Order

Register controls inside `-OnStart`:

```powershell
$application.Focus.SetFocusOrder(@('username', 'password', 'submit'))
```

Synchronize focus state in `Update` and `View`:

```powershell
foreach ($ctrl in $state.Controls) {
    $ctrl.Focused = $application.Focus.IsFocused($ctrl.Id)
}
```

## Modal Focus Trapping

When opening a modal overlay or dialog, push a temporary focus trap so `Tab` stays confined cleanly inside modal controls, then pop it upon close to restore the previously focused control:

```powershell
$focus.PushTrap(@('confirmBtn', 'cancelBtn'))
# ... later when closed:
$focus.PopTrap()
```
