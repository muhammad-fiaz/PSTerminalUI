---
title: State Management
description: Application-scoped state models and stateful widget controllers (ListState, TableState, TextInputState, ScrollbarState).
keywords:
  - PSTerminalUI state management
  - PsterminalUiListState
  - PsterminalUiTableState
  - stateful terminal widgets
---

# State Management

PSTerminalUI keeps application data isolated per `PsterminalUiApplication` instance cleanly-no hidden global state is required.

## Application State (`-State`)

Pass any hashtable, `[PSCustomObject]`, or typed PowerShell object to `New-PSTerminalUIApplication -State $state`. Every `-Update`, `-OnEvent`, `-OnStart`, `-OnStop`, and `-View` invocation receives that exact reference directly.

## Widget State Containers

Interactive and scrollable widgets separate render templates from persistent UI state:

- `PsterminalUiListState` - Tracks `.Selected` and vertical scroll `.Offset`
- `PsterminalUiTableState` - Tracks `.SelectedRow`, `.SelectedColumn`, and row `.Offset`
- `PsterminalUiTextInputState` - Tracks `.Text`, `.CursorIndex`, `.ScrollOffset`, and `.ValidationError`
- `PsterminalUiTextAreaState` - Tracks multi-line `.Lines`, `.CursorRow`/`.CursorCol`, and scroll offsets
- `PsterminalUiDropdownState` - Tracks `.IsOpen`, `.SelectedIndex`, and `.HighlightedIndex`
- `PsterminalUiScrollbarState` & `PsterminalUiViewportState` - Track scrollable ranges and offsets
