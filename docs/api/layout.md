---
title: Layout & Geometry API
description: Cmdlet reference for New-PSTerminalUIRect, New-PSTerminalUIPadding, New-PSTerminalUIMargin, New-PSTerminalUIConstraint, New-PSTerminalUILayout, and Split-PSTerminalUILayout.
keywords:
  - New-PSTerminalUIRect New-PSTerminalUIConstraint
  - New-PSTerminalUILayout Split-PSTerminalUILayout
  - New-PSTerminalUIPadding New-PSTerminalUIMargin
---

# Layout & Geometry API

## Geometry Cmdlets

- `New-PSTerminalUIRect [-X <Int32>] [-Y <Int32>] [-Width <Int32>] [-Height <Int32>]` -> `PsterminalUiRect`
- `New-PSTerminalUIPadding [-Uniform <Int32>] [-Horizontal <Int32>] [-Vertical <Int32>] [-Left <Int32>] [-Right <Int32>] [-Top <Int32>] [-Bottom <Int32>]` -> `PsterminalUiPadding`
- `New-PSTerminalUIMargin [-Uniform <Int32>] [-Horizontal <Int32>] [-Vertical <Int32>]` -> `PsterminalUiMargin`

## Constraint & Layout Cmdlets

- `New-PSTerminalUIConstraint` (`-Length`, `-Percentage`, `-Min`, `-Max`, `-Fill`, or `-Numerator` + `-Denominator`) -> `PsterminalUiConstraint`
- `New-PSTerminalUILayout [-Direction <Horizontal|Vertical>] [-Constraints <PsterminalUiConstraint[]>] [-Flex <PsterminalUiFlex>] [-Spacing <Int32>] [-Margin <PsterminalUiMargin>]` -> `PsterminalUiLayout`
- `Split-PSTerminalUILayout -Area <PsterminalUiRect> -Layout <PsterminalUiLayout> [-IncludeSpacers]` or `-Area <PsterminalUiRect> -Direction <PsterminalUiDirection> -Constraints <PsterminalUiConstraint[]> [-Flex <PsterminalUiFlex>] [-Spacing <Int32>] [-Margin <PsterminalUiMargin>] [-IncludeSpacers]` -> `PsterminalUiRect[]` or `PsterminalUiLayoutSolution`
