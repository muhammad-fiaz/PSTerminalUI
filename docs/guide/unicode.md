---
title: Unicode & Text Processing
description: Terminal column width measurement, grapheme segmentation, East Asian wide characters, combining marks, and ANSI-to-RichText conversion.
keywords:
  - Unicode display width PowerShell
  - Get-PSTerminalUIStringWidth
  - CJK emoji terminal cells
  - ConvertFrom-PSTerminalUIAnsi
---

# Unicode & Text Processing

Never equate `[string].Length` (UTF-16 code unit count) with terminal column width. Emoji, surrogate pairs, combining diacritics, and CJK characters frequently span `0`, `1`, or `2` terminal columns.

## Grapheme Width Engine (`PsterminalUiUnicode`)

Use `Get-PSTerminalUIStringWidth` to measure visible columns reliably across Windows, Linux, and macOS:

```powershell
Get-PSTerminalUIStringWidth -Text 'Hello'          # 5
Get-PSTerminalUIStringWidth -Text '日本語'          # 6 (two columns per wide glyph)
Get-PSTerminalUIStringWidth -Text "e`u{0301}"      # 1 (base char + combining acute accent)
Get-PSTerminalUIStringWidth -Text "`u{2764}`u{FE0F}" # 2 (heart + VS16 presentation selector)
```

## Wide Character Buffer Safety

When writing into `PsterminalUiBuffer`, PSTerminalUI:

1. Drops a double-width glyph cleanly rather than writing half a glyph across the right clipping boundary.
2. Attaches zero-width combining marks onto the previous valid cell.
3. Emits trailing-cell cleanup updates whenever a narrower glyph overwrites an earlier wide glyph or uncertain-width VS16 sequence.
