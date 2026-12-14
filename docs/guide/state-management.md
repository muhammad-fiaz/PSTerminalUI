---
title: State Management
description: Application-scoped state models and stateful widget controllers (ListState, TableState, TextInputState, ScrollbarState).
keywords:
  - PSTUI state management
  - PstuiListState
  - PstuiTableState
  - stateful terminal widgets
---

# State Management

PSTUI keeps application data isolated per `PstuiApplication` instance cleanly-no hidden global state is required.

## Application State (`-State`)

Pass any hashtable, `[PSCustomObject]`, or typed PowerShell object to `New-PSTUIApplication -State $state`. Every `-Update`, `-OnEvent`, `-OnStart`, `-OnStop`, and `-View` invocation receives that exact reference directly.

## Widget State Containers

Interactive and scrollable widgets separate render templates from persistent UI state:

- `PstuiListState` - Tracks `.Selected` and vertical scroll `.Offset`
- `PstuiTableState` - Tracks `.SelectedRow`, `.SelectedColumn`, and row `.Offset`
- `PstuiTextInputState` - Tracks `.Text`, `.CursorIndex`, `.ScrollOffset`, and `.ValidationError`
- `PstuiTextAreaState` - Tracks multi-line `.Lines`, `.CursorRow`/`.CursorCol`, and scroll offsets
- `PstuiDropdownState` - Tracks `.IsOpen`, `.SelectedIndex`, and `.HighlightedIndex`
- `PstuiScrollbarState` & `PstuiViewportState` - Track scrollable ranges and offsets
