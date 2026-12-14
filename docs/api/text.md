---
title: Text & Unicode API
description: Reference for New-PSTUISpan, New-PSTUILine, New-PSTUIText, Get-PSTUIStringWidth, and ConvertFrom-PSTUIAnsi.
keywords:
  - New-PSTUISpan New-PSTUILine New-PSTUIText
  - Get-PSTUIStringWidth
  - ConvertFrom-PSTUIAnsi
---

# Text & Unicode API

- `New-PSTUISpan [-Content] <String> [-Style <PstuiStyle>]` -> `PstuiSpan`
- `New-PSTUILine [[-Spans] <Object[]>] [-Style <PstuiStyle>] [-Alignment <Nullable[PstuiAlignment]>]` -> `PstuiLine`
- `New-PSTUIText [[-Content] <Object>] [-Style <PstuiStyle>] [-Alignment <Nullable[PstuiAlignment]>]` -> `PstuiText`
- `Get-PSTUIStringWidth [-Text] <String>` -> `Int32` (accurate terminal display column count across ASCII, CJK, combining marks, and VS16 sequences)
- `ConvertFrom-PSTUIAnsi [-Text] <String>` -> `PstuiText` (parses SGR color/modifier sequences safely into styled spans)
