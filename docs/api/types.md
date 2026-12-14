---
title: Public Types & Enums
description: Overview of exported Pstui* classes, event records, state containers, and enumerations registered by TypeRegistry.
keywords:
  - PSTUI types enums
  - PstuiDirection PstuiFlex
  - PstuiKey PstuiBorderType
  - PstuiApplication PstuiTerminal
---

# Public Types & Enums

When you run `Import-Module PSTUI`, `src/Core/TypeRegistry.ps1` registers all public `Pstui*` types into PowerShell's session `TypeAccelerators`.

## Key Enumerations

- **Layout & Geometry**: `PstuiDirection`, `PstuiAlignment`, `PstuiVerticalAlignment`, `PstuiFlex`, `PstuiConstraintKind`, `PstuiOrientation`, `PstuiViewportMode`
- **Visual & Styling**: `PstuiBorderType`, `PstuiBorders` (`Flags`), `PstuiMergeStrategy`, `PstuiTitlePosition`, `PstuiColorKind`, `PstuiColorDepth`, `PstuiModifier` (`Flags`), `PstuiStatusLevel`, `PstuiSpinnerStyle`, `PstuiChartGraphType`, `PstuiChartMarker`, `PstuiTooltipPlacement`, `PstuiScrollbarOrientation`, `PstuiListDirection`, `PstuiHighlightSpacing`
- **Input & Diagnostics**: `PstuiKey`, `PstuiKeyModifiers` (`Flags`), `PstuiMouseAction`, `PstuiMouseButton`, `PstuiEventKind`, `PstuiClearType`, `PstuiDiagnosticLevel`, `PstuiCellDiffOption`

## Key Public Classes

- **Runtime**: `PstuiApplication`, `PstuiTerminal`, `PstuiFrame`, `PstuiCompletedFrame`, `PstuiBackend`, `PstuiConsoleBackend`, `PstuiTestBackend`, `PstuiBuffer`, `PstuiCell`, `PstuiDiffUpdate`
- **State**: `PstuiListState`, `PstuiTableState`, `PstuiTextInputState`, `PstuiTextAreaState`, `PstuiDropdownState`, `PstuiScrollbarState`, `PstuiViewportState`, `PstuiFocusManager`, `PstuiKeyMap`
- **Events**: `PstuiEvent`, `PstuiKeyEvent`, `PstuiMouseEvent`, `PstuiPasteEvent`, `PstuiResizeEvent`, `PstuiTickEvent`
