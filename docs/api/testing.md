---
title: Testing & Buffers API
description: Reference for New-PSTerminalUITestBackend, New-PSTerminalUIBuffer, New-PSTerminalUIKeyEvent, New-PSTerminalUIMouseEvent, New-PSTerminalUIFocusManager, and Export-PSTerminalUIBufferText.
keywords:
  - New-PSTerminalUITestBackend New-PSTerminalUIBuffer
  - New-PSTerminalUIKeyEvent New-PSTerminalUIMouseEvent
  - New-PSTerminalUIFocusManager Export-PSTerminalUIBufferText
---

# Testing & Buffers API

- `New-PSTerminalUITestBackend [[-Width] <Int32>] [[-Height] <Int32>] [-Capabilities <PsterminalUiTerminalCapabilities>]` -> `PsterminalUiTestBackend`
- `New-PSTerminalUIBuffer [[-Area] <PsterminalUiRect>]` or `New-PSTerminalUIBuffer -Lines <String[]>` -> `PsterminalUiBuffer`
- `New-PSTerminalUIKeyEvent [[-Key] <PsterminalUiKey>] [-Character <String>] [-Modifiers <PsterminalUiKeyModifiers>]` -> `PsterminalUiKeyEvent`
- `New-PSTerminalUIMouseEvent -Action <PsterminalUiMouseAction> [-Button <PsterminalUiMouseButton>] -X <Int32> -Y <Int32> [-Modifiers <PsterminalUiKeyModifiers>]` -> `PsterminalUiMouseEvent`
- `New-PSTerminalUIFocusManager [[-FocusOrder] <String[]>]` -> `PsterminalUiFocusManager`
- `Export-PSTerminalUIBufferText [-Source] <Object> [-AsLines]` -> Exports screen lines cleanly from a `PsterminalUiBuffer`, `PsterminalUiTestBackend`, or `PsterminalUiCompletedFrame`.
