---
title: Layouts & Constraints
description: Priority-based constraint layout solver supporting Length, Percentage, Ratio, Min, Max, Fill, Flex modes, margins, and spacing.
keywords:
  - PSTUI layouts
  - New-PSTUILayout
  - Split-PSTUILayout
  - PstuiConstraint Flex
---

# Layouts & Constraints

PSTUI calculates bounding rectangles deterministically using constraint priority resolution with bounded solution caching.

## Supported Constraints (`New-PSTUIConstraint`)

| Parameter | Behavior | Example |
| --- | --- | --- |
| `-Length N` | Fixed column/row size | `New-PSTUIConstraint -Length 20` |
| `-Percentage P` | `P%` of available axis after spacing | `New-PSTUIConstraint -Percentage 50` |
| `-Numerator N -Denominator D` | Exact fractional ratio `N / D` | `New-PSTUIConstraint -Numerator 1 -Denominator 3` |
| `-Min N` | Guarantees at least `N` cells | `New-PSTUIConstraint -Min 10` |
| `-Max N` | Clamps at most `N` cells | `New-PSTUIConstraint -Max 40` |
| `-Fill W` | Shares remaining unassigned space proportionally by weight `W` | `New-PSTUIConstraint -Fill 1` |

## Spacing, Margins & Flex Justification

- `-Margin (New-PSTUIMargin -Horizontal 2 -Vertical 1)` shrinks the outer rectangle cleanly before splitting.
- `-Spacing N` adds positive gap cells (`N > 0`) or negative cell overlap (`N < 0`) between segments.
- `-Flex` controls distribution when constraints do not consume 100% of available space: `Start`, `Center`, `End`, `SpaceBetween`, `SpaceAround`, `SpaceEvenly`, and `Legacy`.

```powershell
$layout = New-PSTUILayout -Direction Horizontal -Spacing 1 -Constraints @(
    (New-PSTUIConstraint -Length 24),
    (New-PSTUIConstraint -Fill 1)
)
$panes = Split-PSTUILayout -Layout $layout -Area $frame.Area
```

- Next: [Responsive Layouts](/guide/responsive-layouts)
