---
title: Responsive Layouts
description: Adapting UI hierarchy, breakpoints, and narrow terminal fallbacks cleanly on resize events in PSTUI.
keywords:
  - responsive TUI PowerShell
  - PstuiResizeEvent
  - narrow terminal degradation
  - dynamic breakpoints
---

# Responsive Layouts

Terminal users regularly resize panes, split terminal tabs, or run scripts inside compact SSH windows. Never hardcode fixed `80x24` screen assumptions. Because `$frame.Area` recalculates on every frame automatically when `PstuiTerminal` detects changed console dimensions, your layout logic responds in a single place inside `-View`.

## How Responsive Adaptation Works

1. `PstuiTerminal.Draw()` queries `$backend.GetSize()` before creating `$frame`.
2. If width or height changed, internal cell buffers resize automatically and clear stale off-edge regions cleanly.
3. Your `-View` scriptblock reads `$frame.Area.Width` and `$frame.Area.Height` and selects an appropriate layout structure.

## Complete Self-Contained Responsive Example

Save as `responsive-app.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$app = New-PSTUIApplication -Title 'Responsive Layout Demo' -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $w = $frame.Area.Width
    $mode = if ($w -ge 90) { 'Wide' } elseif ($w -ge 50) { 'Medium' } else { 'Compact' }

    $cardA = New-PSTUIPanel -Title 'Compute' -Child (New-PSTUITextWidget -Text 'Nodes: 12')
    $cardB = New-PSTUIPanel -Title 'Storage' -Child (New-PSTUITextWidget -Text 'Used: 64%')
    $cardC = New-PSTUIPanel -Title 'Network' -Child (New-PSTUITextWidget -Text '420 MB/s')

    if ($mode -eq 'Wide') {
        # Three columns side by side on wide monitors
        $main = New-PSTUIRow -Children @($cardA, $cardB, $cardC) -Spacing 1 -Constraints @(
            (New-PSTUIConstraint -Numerator 1 -Denominator 3),
            (New-PSTUIConstraint -Numerator 1 -Denominator 3),
            (New-PSTUIConstraint -Fill 1)
        )
    }
    elseif ($mode -eq 'Medium') {
        # Two columns on top, full-width Network row underneath
        $topRow = New-PSTUIRow -Children @($cardA, $cardB) -Spacing 1
        $main = New-PSTUIColumn -Children @($topRow, $cardC)
    }
    else {
        # Single vertical stack on narrow terminals
        $main = New-PSTUIColumn -Children @($cardA, $cardB, $cardC)
    }

    $root = New-PSTUIColumn -Children @(
        $main,
        (New-PSTUIStatus -LeftText "Breakpoint: $mode ($($w)x$($frame.Area.Height))" -RightText 'Resize window | q: Exit' -Level Info)
    ) -Constraints @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )

    $frame.RenderWidget($root, $frame.Area)
}

Start-PSTUIApplication -Application $app
```

Run it via `pwsh -NoProfile -File .\responsive-app.ps1`.

### Illustrative Layout Transitions

**Wide (`Width >= 90`)**:

```text
╭Compute───────────────╮ ╭Storage───────────────╮ ╭Network───────────────╮
│Nodes: 12             │ │Used: 64%             │ │420 MB/s              │
╰──────────────────────╯ ╰──────────────────────╯ ╰──────────────────────╯
```

**Compact (`Width < 50`)**:

```text
╭Compute──────────────────────╮
│Nodes: 12                    │
╰─────────────────────────────╯
╭Storage──────────────────────╮
│Used: 64%                    │
╰─────────────────────────────╯
╭Network──────────────────────╮
│420 MB/s                     │
╰─────────────────────────────╯
```

## Common Pitfalls

- **Hardcoded child widths**: Avoid passing fixed `Length` constraints wider than narrow screens without keeping at least one `Fill` or `Min` segment.
- **Boundary safety**: All built-in PSTUI widgets intersect against `$buffer.Area`, preventing panics even on `1x1` terminal sizes.

- Related: [Layouts & Constraints](/guide/layouts) · [Terminal Backends](/guide/terminal-backends)
