---
title: Testing & Buffers API
description: Reference for New-PSTUITestBackend, New-PSTUIBuffer, New-PSTUIKeyEvent, New-PSTUIMouseEvent, New-PSTUIFocusManager, and Export-PSTUIBufferText.
keywords:
  - New-PSTUITestBackend New-PSTUIBuffer
  - New-PSTUIKeyEvent New-PSTUIMouseEvent
  - New-PSTUIFocusManager Export-PSTUIBufferText
---

# Testing & Buffers API

- `New-PSTUITestBackend [[-Width] <Int32>] [[-Height] <Int32>] [-Capabilities <PstuiTerminalCapabilities>]` -> `PstuiTestBackend`
- `New-PSTUIBuffer [[-Area] <PstuiRect>]` or `New-PSTUIBuffer -Lines <String[]>` -> `PstuiBuffer`
- `New-PSTUIKeyEvent [[-Key] <PstuiKey>] [-Character <String>] [-Modifiers <PstuiKeyModifiers>]` -> `PstuiKeyEvent`
- `New-PSTUIMouseEvent -Action <PstuiMouseAction> [-Button <PstuiMouseButton>] -X <Int32> -Y <Int32> [-Modifiers <PstuiKeyModifiers>]` -> `PstuiMouseEvent`
- `New-PSTUIFocusManager [[-FocusOrder] <String[]>]` -> `PstuiFocusManager`
- `Export-PSTUIBufferText [-Source] <Object> [-AsLines]` -> Exports screen lines cleanly from a `PstuiBuffer`, `PstuiTestBackend`, or `PstuiCompletedFrame`.
