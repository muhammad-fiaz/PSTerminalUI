---
title: Public Types & Enums
description: Overview of exported PsterminalUi* classes, event records, state containers, and enumerations registered by TypeRegistry.
keywords:
  - PSTerminalUI types enums
  - PsterminalUiDirection PsterminalUiFlex
  - PsterminalUiKey PsterminalUiBorderType
  - PsterminalUiApplication PsterminalUiTerminal
---

# Public Types & Enums

When you run `Import-Module PSTerminalUI`, `src/Core/TypeRegistry.ps1` registers all public `PsterminalUi*` types into PowerShell's session `TypeAccelerators`.

## Key Enumerations

- **Layout & Geometry**: `PsterminalUiDirection`, `PsterminalUiAlignment`, `PsterminalUiVerticalAlignment`, `PsterminalUiFlex`, `PsterminalUiConstraintKind`, `PsterminalUiOrientation`, `PsterminalUiViewportMode`
- **Visual & Styling**: `PsterminalUiBorderType`, `PsterminalUiBorders` (`Flags`), `PsterminalUiMergeStrategy`, `PsterminalUiTitlePosition`, `PsterminalUiColorKind`, `PsterminalUiColorDepth`, `PsterminalUiModifier` (`Flags`), `PsterminalUiStatusLevel`, `PsterminalUiSpinnerStyle`, `PsterminalUiChartGraphType`, `PsterminalUiChartMarker`, `PsterminalUiTooltipPlacement`, `PsterminalUiScrollbarOrientation`, `PsterminalUiListDirection`, `PsterminalUiHighlightSpacing`
- **Input & Diagnostics**: `PsterminalUiKey`, `PsterminalUiKeyModifiers` (`Flags`), `PsterminalUiMouseAction`, `PsterminalUiMouseButton`, `PsterminalUiEventKind`, `PsterminalUiClearType`, `PsterminalUiDiagnosticLevel`, `PsterminalUiCellDiffOption`

## Key Public Classes

- **Runtime**: `PsterminalUiApplication`, `PsterminalUiTerminal`, `PsterminalUiFrame`, `PsterminalUiCompletedFrame`, `PsterminalUiBackend`, `PsterminalUiConsoleBackend`, `PsterminalUiTestBackend`, `PsterminalUiBuffer`, `PsterminalUiCell`, `PsterminalUiDiffUpdate`
- **State**: `PsterminalUiListState`, `PsterminalUiTableState`, `PsterminalUiTextInputState`, `PsterminalUiTextAreaState`, `PsterminalUiDropdownState`, `PsterminalUiScrollbarState`, `PsterminalUiViewportState`, `PsterminalUiFocusManager`, `PsterminalUiKeyMap`
- **Events**: `PsterminalUiEvent`, `PsterminalUiKeyEvent`, `PsterminalUiMouseEvent`, `PsterminalUiPasteEvent`, `PsterminalUiResizeEvent`, `PsterminalUiTickEvent`
