---
title: Troubleshooting
description: Common solutions for redirected stream errors, terminal capability fallbacks, strict-mode issues, and display misalignment.
keywords:
  - PSTerminalUI troubleshooting
  - redirected stdin stdout error
  - terminal capability dumb fallback
  - Unicode glyph width alignment
---

# Troubleshooting

## `ConsoleBackend requires an interactive terminal`

This error occurs when stdin or stdout is redirected (for example inside CI runners or IDE capture tools). For automated runs or tests, pass a `PsterminalUiTestBackend` instance:

```powershell
$backend = New-PSTerminalUITestBackend -Width 80 -Height 24
Start-PSTerminalUIApplication -Application (New-PSTerminalUIApplication -Backend $backend -MaxFrames 1 -View { ... })
```

## Colors Not Rendering (`ColorDepth = None`)

Check whether `$env:NO_COLOR` is set in your shell environment, or inspect detected flags with:

```powershell
Get-PSTerminalUICapability | Format-List
```

## Borders or Box Alignment Look Shifted

- Ensure your terminal font renders box-drawing glyphs (`╭─╮│╰╯`) cleanly in monospace, or pass `-Ascii` to widgets (`New-PSTerminalUIBlock -BorderType Ascii`, `New-PSTerminalUIProgressBar -Ascii`).
- Verify string column calculations use `Get-PSTerminalUIStringWidth` rather than `.Length` for strings containing CJK glyphs, diacritics, or emoji.
