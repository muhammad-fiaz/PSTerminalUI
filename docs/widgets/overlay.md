---
title: Overlay Widgets
description: Layered Popup, dimmed Modal, interactive Dialog prompts, anchored Tooltips, and Notification toasts in PSTerminalUI.
keywords:
  - New-PSTerminalUIDialog
  - New-PSTerminalUIModal New-PSTerminalUIPopup
  - New-PSTerminalUITooltip Notification
  - stacked overlay rendering
---

# Overlay Widgets

Overlays paint floating UI surfaces cleanly above existing views without erasing surrounding screen layouts outside the popup box. Combine `New-PSTerminalUIStack` with `New-PSTerminalUIDialog` or `New-PSTerminalUIModal` so background layers render first and overlays render cleanly on top.

## Complete Interactive Dialog Overlay Example

Save as `dialog-overlay.ps1` and run via `pwsh -NoProfile -File .\dialog-overlay.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$state = @{ Result = 'Choose Yes/No with Left/Right + Enter (d reopens, q exits)' }
$dialog = New-PSTerminalUIDialog -Title 'Confirm Restart' -Message 'Restart background telemetry worker now?' -Buttons @('Yes', 'No') -OnResult {
    param($choice)
    $state.Result = "User selected: $choice (Press d to reopen dialog or q to quit)"
}

$app = New-PSTerminalUIApplication -Title 'Overlay Dialog Demo' -State $state -OnStart {
    param($st, $application)
    $application.Notify('Worker Ready', 'Overlay system initialized.', [PsterminalUiStatusLevel]::Info, 4.0)
} -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent] -and $ev.Character -eq 'q') { return 'Quit' }
    if ($dialog.IsOpen) {
        $null = $dialog.HandleEvent($ev, $st)
    }
    elseif ($ev -is [PsterminalUiKeyEvent] -and $ev.Character -eq 'd') {
        $dialog.IsOpen = $true
    }
} -View {
    param($frame, $st, $application)
    $bg = New-PSTerminalUIPanel -Title 'Main Workspace' -Child (
        New-PSTerminalUIParagraph -Text "Background workspace remains intact beneath modals.`n`n$($st.Result)" -Wrap
    )
    if ($dialog.IsOpen) {
        $frame.RenderWidget((New-PSTerminalUIStack -Children @($bg, $dialog)), $frame.Area)
    }
    else {
        $frame.RenderWidget($bg, $frame.Area)
    }
}

Start-PSTerminalUIApplication -Application $app
```

## Overlay Components

- **`Popup` (`New-PSTerminalUIPopup`)**: Clears its footprint cleanly before rendering a centered bordered container sized by `-WidthPercent`/`-HeightPercent` or explicit dimensions.
- **`Modal` (`New-PSTerminalUIModal`)**: Adds backdrop dimming behind centered overlays unless `-NoBackdropDim` is specified.
- **`Dialog` (`New-PSTerminalUIDialog`)**: Complete prompt widget handling Left/Right/Tab button selection, `Enter` confirmation, `Escape` dismissal, mouse clicks, and `-OnResult`.
- **`Tooltip` (`New-PSTerminalUITooltip`)**: Places explanatory labels above, below, left, or right of a target `-Anchor` `PsterminalUiRect`, clamping cleanly inside terminal edges.
- **`Notification` (`$app.Notify(...)` / `New-PSTerminalUINotification`)**: Displays timed toast notifications in screen corners with automatic expiration.
