---
title: Layout Widgets
description: Composable container widgets (Container, Panel, Row, Column, Grid, Flex, Stack) with complete runnable examples.
keywords:
  - New-PSTerminalUIPanel
  - New-PSTerminalUIRow New-PSTerminalUIColumn
  - New-PSTerminalUIGrid New-PSTerminalUIStack
  - New-PSTerminalUIFlex Container
---

# Layout Widgets

Layout widgets arrange child components automatically so you can build structured dashboards without calculating cell offsets manually.

## Complete Grid, Row, Column & Stack Example

Save as `layout-widgets.ps1` and run via `pwsh -NoProfile -File .\layout-widgets.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$app = New-PSTerminalUIApplication -Title 'Layout Widgets Demo' -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $st, $application)
    $header = New-PSTerminalUIPanel -Title 'Header' -Child (New-PSTerminalUITextWidget -Text '2D Grid + Panel + Flex Composition' -Alignment Center)
    $grid = New-PSTerminalUIGrid -Rows @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1)
    ) -Columns @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1)
    ) -RowGap 1 -ColumnGap 1 -Items @(
        @{ Widget = (New-PSTerminalUIPanel -Title 'Banner (ColumnSpan=2)' -Child (New-PSTerminalUITextWidget -Text 'Spans two columns')); Row = 0; Column = 0; ColumnSpan = 2 },
        @{ Widget = (New-PSTerminalUIPanel -Title 'Bottom Left' -Child (New-PSTerminalUITextWidget -Text '50% Width')); Row = 1; Column = 0 },
        @{ Widget = (New-PSTerminalUIPanel -Title 'Bottom Right' -Child (New-PSTerminalUITextWidget -Text '50% Width')); Row = 1; Column = 1 }
    )
    $footer = New-PSTerminalUIFlex -Direction Horizontal -Flex SpaceBetween -Children @(
        (New-PSTerminalUIBadge -Text 'ACTIVE'),
        (New-PSTerminalUITextWidget -Text 'Press q or Esc to exit')
    ) -Constraints @(
        (New-PSTerminalUIConstraint -Length 10),
        (New-PSTerminalUIConstraint -Length 24)
    )

    $root = New-PSTerminalUIColumn -Children @($header, $grid, $footer) -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $frame.RenderWidget($root, $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
```

## Widget Reference

- **`Container` (`New-PSTerminalUIContainer`)**: Adds `Margin`, optional `Block`, inner `Padding`, `-MaxWidth`/`-MaxHeight`, and child alignment.
- **`Panel` (`New-PSTerminalUIPanel`)**: Pre-configured `Rounded` titled `Container`.
- **`Row` / `Column` (`New-PSTerminalUIRow`, `New-PSTerminalUIColumn`)**: Split children linearly using `-Constraints`, `-Spacing`, and `-Flex`.
- **`Flex` (`New-PSTerminalUIFlex`)**: Directional container defaulting to `SpaceBetween` justification for toolbars and button bars.
- **`Grid` (`New-PSTerminalUIGrid`)**: Two-dimensional grid supporting `Row`, `Column`, `RowSpan`, `ColumnSpan`, `-RowGap`, and `-ColumnGap`.
- **`Stack` (`New-PSTerminalUIStack`)**: Composites overlapping widgets back-to-front over identical coordinates cleanly.

- Next: [Interactive Widgets](/widgets/interactive)
