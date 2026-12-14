---
title: Navigation & Scroll
description: Scrollbars (vertical and horizontal) and interactive scrollable Viewport containers with working PowerShell examples.
keywords:
  - New-PSTUIViewport
  - New-PSTUIScrollbar
  - scrollable terminal container
  - Up Down PageUp PageDown scrolling
---

# Navigation & Scroll

When content height or width exceeds available terminal space, `New-PSTUIViewport` clips an oversized child widget cleanly into a scrollable viewport and renders a synchronized scrollbar alongside it.

## Complete Scrollable Viewport Script

Save as `scrollable-logs.ps1` and run via `pwsh -NoProfile -File .\scrollable-logs.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$logLines = (1..50 | ForEach-Object { "Event #{0:D2} | Timestamp $(Get-Date -Format 'HH:mm:ss') | Connection verified" -f $_ }) -join "`n"
$viewport = New-PSTUIViewport `
    -Child (New-PSTUITextWidget -Text $logLines) `
    -ContentWidth 70 `
    -ContentHeight 50 `
    -Focused `
    -Block (New-PSTUIBlock -Title ' Log Viewer (Up/Down/PageUp/PageDown/Home/End | q: Exit) ')

$app = New-PSTUIApplication -Title 'Viewport & Scrollbar' -EnableMouse -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
    $null = $viewport.HandleEvent($ev, $st)
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $frame.RenderWidget($viewport, $rows[0])
    $frame.RenderWidget((New-PSTUIStatus -LeftText "Scroll Offset Y: $($viewport.State.OffsetY)" -RightText 'Up/Down/PgUp/PgDn | q: Exit'), $rows[1])
}

Start-PSTUIApplication -Application $app
```

## Scrollbar Options

- **`New-PSTUIScrollbar`**: Renders customizable proportional thumbs (`VerticalRight`, `VerticalLeft`, `HorizontalBottom`, `HorizontalTop`) driven by `PstuiScrollbarState`.
- **`New-PSTUIViewport`**: Handles keyboard `Up`, `Down`, `Left`, `Right`, `PageUp`, `PageDown`, `Home`, `End`, and mouse wheel scroll events seamlessly via `.HandleEvent($event, $context)`.
