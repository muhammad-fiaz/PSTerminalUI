---
title: Mouse Events
description: SGR 1006 mouse tracking setup, button actions, hit-testing widgets, and scroll wheel dispatching.
keywords:
  - SGR mouse PowerShell
  - PsterminalUiMouseEvent
  - terminal mouse click
  - HitTest PSTerminalUI
---

# Mouse Events

Pass `-EnableMouse` to `New-PSTerminalUIApplication` to request SGR 1006 mouse capture (`?1000;1002;1006h`) during interactive execution cleanly. Mouse reporting is disabled automatically on shutdown.

## Hit Testing Widgets

Every `PsterminalUiWidget` records `$this.LastRenderedArea` during rendering and provides `$widget.HitTest($x, $y)`:

```powershell
if ($event -is [PsterminalUiMouseEvent]) {
    $null = $button.HandleEvent($event, $state)
}
```

Interactive widgets including `Button`, `Checkbox`, `RadioGroup`, `Dropdown`, `List`, `Table`, `Tabs`, `Menu`, `Dialog`, and `Viewport` handle mouse clicks and scroll wheels automatically inside their `HandleEvent` methods.
