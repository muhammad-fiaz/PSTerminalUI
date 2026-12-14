---
title: Overlay Widgets
description: Layered Popup, dimmed Modal, interactive Dialog prompts, anchored Tooltips, and Notification toasts in PSTUI.
keywords:
  - New-PSTUIDialog
  - New-PSTUIModal New-PSTUIPopup
  - New-PSTUITooltip Notification
  - stacked overlay rendering
---

# Overlay Widgets

Overlays paint floating UI surfaces cleanly above existing views without erasing surrounding screen layouts outside the popup box. Combine `New-PSTUIStack` with `New-PSTUIDialog` or `New-PSTUIModal` so background layers render first and overlays render cleanly on top.

## Complete Interactive Dialog Overlay Example

Save as `dialog-overlay.ps1` and run via `pwsh -NoProfile -File .\dialog-overlay.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$state = @{ Result = 'Choose Yes/No with Left/Right + Enter (d reopens, q exits)' }
$dialog = New-PSTUIDialog -Title 'Confirm Restart' -Message 'Restart background telemetry worker now?' -Buttons @('Yes', 'No') -OnResult {
    param($choice)
    $state.Result = "User selected: $choice (Press d to reopen dialog or q to quit)"
}

$app = New-PSTUIApplication -Title 'Overlay Dialog Demo' -State $state -OnStart {
    param($st, $application)
    $application.Notify('Worker Ready', 'Overlay system initialized.', [PstuiStatusLevel]::Info, 4.0)
} -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent] -and $ev.Character -eq 'q') { return 'Quit' }
    if ($dialog.IsOpen) {
        $null = $dialog.HandleEvent($ev, $st)
    }
    elseif ($ev -is [PstuiKeyEvent] -and $ev.Character -eq 'd') {
        $dialog.IsOpen = $true
    }
} -View {
    param($frame, $st, $application)
    $bg = New-PSTUIPanel -Title 'Main Workspace' -Child (
        New-PSTUIParagraph -Text "Background workspace remains intact beneath modals.`n`n$($st.Result)" -Wrap
    )
    if ($dialog.IsOpen) {
        $frame.RenderWidget((New-PSTUIStack -Children @($bg, $dialog)), $frame.Area)
    }
    else {
        $frame.RenderWidget($bg, $frame.Area)
    }
}

Start-PSTUIApplication -Application $app
```

## Overlay Components

- **`Popup` (`New-PSTUIPopup`)**: Clears its footprint cleanly before rendering a centered bordered container sized by `-WidthPercent`/`-HeightPercent` or explicit dimensions.
- **`Modal` (`New-PSTUIModal`)**: Adds backdrop dimming behind centered overlays unless `-NoBackdropDim` is specified.
- **`Dialog` (`New-PSTUIDialog`)**: Complete prompt widget handling Left/Right/Tab button selection, `Enter` confirmation, `Escape` dismissal, mouse clicks, and `-OnResult`.
- **`Tooltip` (`New-PSTUITooltip`)**: Places explanatory labels above, below, left, or right of a target `-Anchor` `PstuiRect`, clamping cleanly inside terminal edges.
- **`Notification` (`$app.Notify(...)` / `New-PSTUINotification`)**: Displays timed toast notifications in screen corners with automatic expiration.
