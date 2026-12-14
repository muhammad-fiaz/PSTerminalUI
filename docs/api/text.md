---
title: Text & Unicode API
description: Reference for New-PSTerminalUISpan, New-PSTerminalUILine, New-PSTerminalUIText, Get-PSTerminalUIStringWidth, and ConvertFrom-PSTerminalUIAnsi.
keywords:
  - New-PSTerminalUISpan New-PSTerminalUILine New-PSTerminalUIText
  - Get-PSTerminalUIStringWidth
  - ConvertFrom-PSTerminalUIAnsi
---

# Text & Unicode API

- `New-PSTerminalUISpan [-Content] <String> [-Style <PsterminalUiStyle>]` -> `PsterminalUiSpan`
- `New-PSTerminalUILine [[-Spans] <Object[]>] [-Style <PsterminalUiStyle>] [-Alignment <Nullable[PsterminalUiAlignment]>]` -> `PsterminalUiLine`
- `New-PSTerminalUIText [[-Content] <Object>] [-Style <PsterminalUiStyle>] [-Alignment <Nullable[PsterminalUiAlignment]>]` -> `PsterminalUiText`
- `Get-PSTerminalUIStringWidth [-Text] <String>` -> `Int32` (accurate terminal display column count across ASCII, CJK, combining marks, and VS16 sequences)
- `ConvertFrom-PSTerminalUIAnsi [-Text] <String>` -> `PsterminalUiText` (parses SGR color/modifier sequences safely into styled spans)
