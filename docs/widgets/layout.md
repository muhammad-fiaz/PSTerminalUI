---
title: Layout Widgets
description: Composable container widgets (Container, Panel, Row, Column, Grid, Flex, Stack) with complete runnable examples.
keywords:
  - New-PSTUIPanel
  - New-PSTUIRow New-PSTUIColumn
  - New-PSTUIGrid New-PSTUIStack
  - New-PSTUIFlex Container
---

# Layout Widgets

Layout widgets arrange child components automatically so you can build structured dashboards without calculating cell offsets manually.

## Complete Grid, Row, Column & Stack Example

Save as `layout-widgets.ps1` and run via `pwsh -NoProfile -File .\layout-widgets.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$app = New-PSTUIApplication -Title 'Layout Widgets Demo' -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $st, $application)
    $header = New-PSTUIPanel -Title 'Header' -Child (New-PSTUITextWidget -Text '2D Grid + Panel + Flex Composition' -Alignment Center)
    $grid = New-PSTUIGrid -Rows @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1)
    ) -Columns @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1)
    ) -RowGap 1 -ColumnGap 1 -Items @(
        @{ Widget = (New-PSTUIPanel -Title 'Banner (ColumnSpan=2)' -Child (New-PSTUITextWidget -Text 'Spans two columns')); Row = 0; Column = 0; ColumnSpan = 2 },
        @{ Widget = (New-PSTUIPanel -Title 'Bottom Left' -Child (New-PSTUITextWidget -Text '50% Width')); Row = 1; Column = 0 },
        @{ Widget = (New-PSTUIPanel -Title 'Bottom Right' -Child (New-PSTUITextWidget -Text '50% Width')); Row = 1; Column = 1 }
    )
    $footer = New-PSTUIFlex -Direction Horizontal -Flex SpaceBetween -Children @(
        (New-PSTUIBadge -Text 'ACTIVE'),
        (New-PSTUITextWidget -Text 'Press q or Esc to exit')
    ) -Constraints @(
        (New-PSTUIConstraint -Length 10),
        (New-PSTUIConstraint -Length 24)
    )

    $root = New-PSTUIColumn -Children @($header, $grid, $footer) -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Length 1)
    )
    $frame.RenderWidget($root, $frame.Area)
}

Start-PSTUIApplication -Application $app
```

## Widget Reference

- **`Container` (`New-PSTUIContainer`)**: Adds `Margin`, optional `Block`, inner `Padding`, `-MaxWidth`/`-MaxHeight`, and child alignment.
- **`Panel` (`New-PSTUIPanel`)**: Pre-configured `Rounded` titled `Container`.
- **`Row` / `Column` (`New-PSTUIRow`, `New-PSTUIColumn`)**: Split children linearly using `-Constraints`, `-Spacing`, and `-Flex`.
- **`Flex` (`New-PSTUIFlex`)**: Directional container defaulting to `SpaceBetween` justification for toolbars and button bars.
- **`Grid` (`New-PSTUIGrid`)**: Two-dimensional grid supporting `Row`, `Column`, `RowSpan`, `ColumnSpan`, `-RowGap`, and `-ColumnGap`.
- **`Stack` (`New-PSTUIStack`)**: Composites overlapping widgets back-to-front over identical coordinates cleanly.

- Next: [Interactive Widgets](/widgets/interactive)
