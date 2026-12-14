---
title: Layout & Geometry API
description: Cmdlet reference for New-PSTUIRect, New-PSTUIPadding, New-PSTUIMargin, New-PSTUIConstraint, New-PSTUILayout, and Split-PSTUILayout.
keywords:
  - New-PSTUIRect New-PSTUIConstraint
  - New-PSTUILayout Split-PSTUILayout
  - New-PSTUIPadding New-PSTUIMargin
---

# Layout & Geometry API

## Geometry Cmdlets

- `New-PSTUIRect [-X <Int32>] [-Y <Int32>] [-Width <Int32>] [-Height <Int32>]` -> `PstuiRect`
- `New-PSTUIPadding [-Uniform <Int32>] [-Horizontal <Int32>] [-Vertical <Int32>] [-Left <Int32>] [-Right <Int32>] [-Top <Int32>] [-Bottom <Int32>]` -> `PstuiPadding`
- `New-PSTUIMargin [-Uniform <Int32>] [-Horizontal <Int32>] [-Vertical <Int32>]` -> `PstuiMargin`

## Constraint & Layout Cmdlets

- `New-PSTUIConstraint` (`-Length`, `-Percentage`, `-Min`, `-Max`, `-Fill`, or `-Numerator` + `-Denominator`) -> `PstuiConstraint`
- `New-PSTUILayout [-Direction <Horizontal|Vertical>] [-Constraints <PstuiConstraint[]>] [-Flex <PstuiFlex>] [-Spacing <Int32>] [-Margin <PstuiMargin>]` -> `PstuiLayout`
- `Split-PSTUILayout -Area <PstuiRect> -Layout <PstuiLayout> [-IncludeSpacers]` or `-Area <PstuiRect> -Direction <PstuiDirection> -Constraints <PstuiConstraint[]> [-Flex <PstuiFlex>] [-Spacing <Int32>] [-Margin <PstuiMargin>] [-IncludeSpacers]` -> `PstuiRect[]` or `PstuiLayoutSolution`
