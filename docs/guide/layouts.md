---
title: Layouts & Constraints
description: Priority-based constraint layout solver supporting Length, Percentage, Ratio, Min, Max, Fill, Flex modes, margins, and spacing.
keywords:
  - PSTerminalUI layouts
  - New-PSTerminalUILayout
  - Split-PSTerminalUILayout
  - PsterminalUiConstraint Flex
---

# Layouts & Constraints

PSTerminalUI calculates bounding rectangles deterministically using constraint priority resolution with bounded solution caching.

## Supported Constraints (`New-PSTerminalUIConstraint`)

| Parameter | Behavior | Example |
| --- | --- | --- |
| `-Length N` | Fixed column/row size | `New-PSTerminalUIConstraint -Length 20` |
| `-Percentage P` | `P%` of available axis after spacing | `New-PSTerminalUIConstraint -Percentage 50` |
| `-Numerator N -Denominator D` | Exact fractional ratio `N / D` | `New-PSTerminalUIConstraint -Numerator 1 -Denominator 3` |
| `-Min N` | Guarantees at least `N` cells | `New-PSTerminalUIConstraint -Min 10` |
| `-Max N` | Clamps at most `N` cells | `New-PSTerminalUIConstraint -Max 40` |
| `-Fill W` | Shares remaining unassigned space proportionally by weight `W` | `New-PSTerminalUIConstraint -Fill 1` |

## Spacing, Margins & Flex Justification

- `-Margin (New-PSTerminalUIMargin -Horizontal 2 -Vertical 1)` shrinks the outer rectangle cleanly before splitting.
- `-Spacing N` adds positive gap cells (`N > 0`) or negative cell overlap (`N < 0`) between segments.
- `-Flex` controls distribution when constraints do not consume 100% of available space: `Start`, `Center`, `End`, `SpaceBetween`, `SpaceAround`, `SpaceEvenly`, and `Legacy`.

```powershell
$layout = New-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Constraints @(
    (New-PSTerminalUIConstraint -Length 24),
    (New-PSTerminalUIConstraint -Fill 1)
)
$panes = Split-PSTerminalUILayout -Layout $layout -Area $frame.Area
```

- Next: [Responsive Layouts](/guide/responsive-layouts)
