<div align="center">

# PSTUI

### Build beautiful, interactive terminal applications with PowerShell.

[![Documentation](https://img.shields.io/badge/Docs-muhammad--fiaz.github.io%2FPSTUI-0ea5e9?style=flat-square&logo=vitepress&logoColor=white)](https://muhammad-fiaz.github.io/PSTUI/)
[![PowerShell](https://img.shields.io/badge/PowerShell-7.4%2B-5391FE?style=flat-square&logo=powershell&logoColor=white)](https://github.com/PowerShell/PowerShell)
[![Platforms](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-475569?style=flat-square)](#supported-platforms)
[![CI](https://github.com/muhammad-fiaz/PSTUI/actions/workflows/ci.yml/badge.svg)](https://github.com/muhammad-fiaz/PSTUI/actions/workflows/ci.yml)
[![Docs Build](https://github.com/muhammad-fiaz/PSTUI/actions/workflows/docs.yml/badge.svg)](https://github.com/muhammad-fiaz/PSTUI/actions/workflows/docs.yml)
[![License: MIT](https://img.shields.io/github/license/muhammad-fiaz/PSTUI?style=flat-square)](./LICENSE)
[![Stars](https://img.shields.io/github/stars/muhammad-fiaz/PSTUI?style=flat-square)](https://github.com/muhammad-fiaz/PSTUI/stargazers)
[![Issues](https://img.shields.io/github/issues/muhammad-fiaz/PSTUI?style=flat-square)](https://github.com/muhammad-fiaz/PSTUI/issues)
[![Pull Requests](https://img.shields.io/github/issues-pr/muhammad-fiaz/PSTUI?style=flat-square)](https://github.com/muhammad-fiaz/PSTUI/pulls)
[![Last Commit](https://img.shields.io/github/last-commit/muhammad-fiaz/PSTUI?style=flat-square)](https://github.com/muhammad-fiaz/PSTUI/commits)
[![GitHub Sponsors](https://img.shields.io/badge/Sponsor-GitHub-ea4aaa?style=flat-square&logo=githubsponsors)](https://github.com/sponsors/muhammad-fiaz)
[![Sponsor Pay](https://img.shields.io/badge/Support-pay.muhammadfiaz.com-2563eb?style=flat-square)](https://pay.muhammadfiaz.com)
![Visitors](https://visitor-badge.laobi.icu/badge?page_id=muhammad-fiaz.PSTUI)

[Documentation](https://muhammad-fiaz.github.io/PSTUI/) ·
[API Reference](https://muhammad-fiaz.github.io/PSTUI/api/) ·
[Quick Start](#quick-start) ·
[Examples](./examples/README.md) ·
[Contributing](./CONTRIBUTING.md)

</div>

PSTUI is a modern, modular PowerShell framework for building interactive terminal applications with reusable widgets, responsive layouts, customizable styling, event handling, state management, and efficient terminal rendering across Windows, Linux, and macOS.

---

<details>
<summary><strong>Table of Contents</strong></summary>

1. [Why Use PSTUI?](#why-use-pstui)
2. [Features](#features)
3. [Prerequisites](#prerequisites)
4. [Supported Platforms](#supported-platforms)
5. [Installation](#installation)
6. [Quick Start](#quick-start)
7. [Examples](#examples)
8. [Testing and Quality Assurance](#testing-and-quality-assurance)
9. [Contributing](#contributing)
10. [License](#license)

</details>

---

## Why Use PSTUI?

- **Native PowerShell Development**: Idiomatic `Verb-Noun` public cmdlets with `[CmdletBinding()]`, pipeline support, strict validation, and Discoverable `Get-Help` pages without leaving PowerShell.
- **Cross-Platform Terminal Support**: Built directly atop cross-platform .NET `System.Console` and ANSI/VT streams, adapting seamlessly between Windows Terminal/ConPTY, modern Linux VTE/xterm terminals, and macOS iTerm2/Terminal.app.
- **Zero External Runtime Dependencies**: Ships purely with PowerShell 7+ scripts and standard .NET BCL APIs-no native binaries, runtime script bridges, or mandatory third-party modules.
- **Composable Layout Engine**: Dynamically recalculate proportions when terminal sizes change using fixed lengths, percentages, ratios, minimum/maximum bounds, weighted fill constraints, and spacing gaps.
- **Rich Widget Library**: Over two dozen modular interactive, layout, telemetry, overlay, and scrollable widgets ready to assemble dashboards, forms, menus, wizards, and monitors.
- **State and Event Isolation**: Deterministic Model / Update / View application loops paired with focus rings, modal focus traps, and keyboard/mouse bindings without global namespace pollution.
- **Efficient Differential Rendering**: Compares successive off-screen cell buffers cleanly and emits minimal batched SGR style changes and cursor movements.
- **Deterministic Headless Testing**: Built-in `PstuiTestBackend` records cell buffers, rendered text lines, cursor coordinates, and encoded ANSI sequences for unit and integration testing in CI.

---

## Features

| Category | Capabilities |
| --- | --- |
| **Core Framework** | Modular `PSTUI.psd1` / `PSTUI.psm1` architecture, diagnostics queue, automatic `Pstui*` type exports, strict-mode compliant |
| **Rendering** | Double-buffered `PstuiTerminal`, cell buffer diffing, deferred cursor tracking, viewport clipping, `Fullscreen` / `Inline` / `Fixed` modes |
| **Layout** | Constraint priority solver (`Min`, `Max`, `Length`, `Percentage`, `Ratio`, `Fill`), 7 `PstuiFlex` modes, margins, padding, gaps, LRU cache |
| **Widgets** | **Basic**: `Block`, `TextWidget`, `Paragraph`, `Spacer`, `Separator`, `Clear`<br>**Layout**: `Container`, `Panel`, `Row`, `Column`, `Grid`, `Flex`, `Stack`<br>**Interactive**: `Button`, `TextInput`, `TextArea`, `Checkbox`, `Radio`, `Select`, `Dropdown`, `List`, `Table`, `Tabs`, `Menu`<br>**Display**: `ProgressBar`, `Gauge`, `Sparkline`, `BarChart`, `Chart` (Braille 2x4), `Spinner`, `Status`, `Badge`, `Breadcrumb`<br>**Overlay & Navigation**: `Popup`, `Modal`, `Dialog`, `Tooltip`, `Notification`, `Scrollbar`, `Viewport` |
| **Styling** | 24-bit `#RRGGBB`/`rgb()` TrueColor, 256-indexed, and 16 named palettes; Bold/Dim/Italic/Underlined/Reversed/CrossedOut modifiers; `Default`, `Dark`, `Light`, `HighContrast` themes + custom semantic themes |
| **Input** | ANSI CSI/SS3 keyboard sequence parser (`F1`–`F12`, modifiers), bracketed paste events, SGR mouse press/drag/scroll coordinates, configurable `PstuiKeyMap` |
| **State Management** | Explicit application state objects, stateful containers (`PstuiListState`, `PstuiTableState`, `PstuiTextInputState`, `PstuiTextAreaState`, `PstuiDropdownState`, `PstuiScrollbarState`, `PstuiViewportState`) |
| **Terminal Backends** | `PstuiConsoleBackend` for live interactive TTYs (alt screen, cursor hide/restore, `OnRemove`/Ctrl+C cleanup) and `PstuiTestBackend` for deterministic tests |
| **Unicode** | Grapheme cluster segmentation, CJK wide characters, zero-width combining marks, VS16 uncertain-width clearing, SGR ANSI-to-RichText parsing |
| **Cross-Platform** | Capability resolution (`NO_COLOR`, `COLORTERM`, `TERM_PROGRAM`, `TERM`), safe console size/stream guards, Terminal.app 256-color cap |
| **Testing** | Pester 5 unit, integration, backend, unicode, layout, widget, and example smoke suites; PSScriptAnalyzer static rules |
| **Extensibility** | Implement custom widgets via `[PstuiWidget]` subclasses or objects providing a `Render($area, $buffer)` method |

---

## Prerequisites

- **PowerShell**: Version **7.4 or higher** (developed and verified on PowerShell **7.7.1**)
- **Interactive Terminal**: Any ANSI/VT-compatible terminal (interactive features) or plain fallback via `PstuiTestBackend`
- **Development Tools** *(optional, for contributors)*: `Pester` 5.5+, `PSScriptAnalyzer`, and [Bun](https://bun.sh/) for building VitePress docs

---

## Supported Platforms

| Operating System | Runtime Target | Status & Notes |
| --- | --- | --- |
| **Windows** | PowerShell 7.4+ (tested on 7.7.1) | **Verified locally** on Windows Terminal / ConPTY and headless CI simulation |
| **Linux** | PowerShell 7.4+ | **Intended / CI-configured** (`ubuntu-latest` GitHub Actions workflow using `PstuiTestBackend`) |
| **macOS** | PowerShell 7.4+ | **Intended / CI-configured** (`macos-latest` workflow; automatically caps Apple Terminal.app to 256 colors) |

> Live interactive visual verification on physical Linux and macOS terminals awaits running in those interactive environments; automated CI exercises all non-interactive logic cleanly via `PstuiTestBackend`.

---

## Installation

### From a Git Source Checkout

Clone the repository and import the module manifest directly:

```powershell
git clone https://github.com/muhammad-fiaz/PSTUI.git
cd PSTUI
Import-Module .\PSTUI.psd1 -Force
```

### Local Module Installation

Copy the repository directory (`PSTUI.psd1`, `PSTUI.psm1`, and `src/`) into any directory listed in `$env:PSModulePath`:

```powershell
# Inspect available module paths on your system
$env:PSModulePath -split [System.IO.Path]::PathSeparator
```

*(Publishing to PowerShell Gallery will be documented once an official release is published.)*

---

## Quick Start

Create a clean interactive PSTUI application using real exported cmdlets:

```powershell
Import-Module .\PSTUI.psd1 -Force

$app = New-PSTUIApplication -Title 'Quick Start' -Update {
    param($state, $event, $application)
    # Return 'Quit' to stop cleanly and restore the user's terminal
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $block = New-PSTUIBlock `
        -Title ' PSTUI Quick Start ' `
        -BottomTitle ' Press q or Esc to quit ' `
        -BorderType Rounded `
        -TitleAlignment Center

    $content = New-PSTUIParagraph `
        -Text "Hello from PSTUI!`nViewport: $($frame.Area.Width)x$($frame.Area.Height)" `
        -Alignment Center `
        -Wrap `
        -Block $block

    $frame.RenderWidget($content, $frame.Area)
}

Start-PSTUIApplication -Application $app
```

---

## Examples

Explore over 65 categorized, beginner-friendly runnable examples in [`examples/README.md`](./examples/README.md), organized into:

- [`examples/basic/`](./examples/basic/) - Hello World, text spans, colors, borders, panels
- [`examples/layouts/`](./examples/layouts/) - Horizontal, vertical, Grid, Flex, nested, and responsive breakpoints
- [`examples/widgets/`](./examples/widgets/) - Individual interactive, display, overlay, and scrolling widget demos
- [`examples/interaction/`](./examples/interaction/) - Keyboard, SGR mouse, focus cycling, form validation, menus
- [`examples/styling/`](./examples/styling/) - Custom themes, dynamic theme switching, modifiers, border flags
- [`examples/advanced/`](./examples/advanced/) - Custom widgets, buffer rendering, wide Unicode, 500-row tables, cleanup
- [`examples/applications/`](./examples/applications/) - Complete sample TUI apps (`system-dashboard.ps1`, `task-manager.ps1`, `file-browser.ps1`, `process-monitor.ps1`, `interactive-calculator.ps1`, `developer-dashboard.ps1`, `form-builder.ps1`, `terminal-notes.ps1`)

---

## Testing and Quality Assurance

```powershell
# 1. Validate manifest and import
Test-ModuleManifest .\PSTUI.psd1 -ErrorAction Stop
Import-Module .\PSTUI.psd1 -Force -ErrorAction Stop

# 2. Discover exported commands and check comment-based help
Get-Command -Module PSTUI
Get-Help New-PSTUIApplication -Full

# 3. Static analysis via PSScriptAnalyzer
Invoke-ScriptAnalyzer -Path .\PSTUI.psd1, .\PSTUI.psm1, .\src -Recurse -Settings .\PSScriptAnalyzerSettings.psd1

# 4. Run all Pester unit, integration, and example smoke tests
Invoke-Pester -Path .\tests -Output Detailed

# 5. Measure rendering & layout throughput
pwsh -NoProfile -File .\tests\Benchmarks\RenderBenchmark.ps1 -Iterations 50
```

---

## Contributing

Contributions, bug reports, feature suggestions, and documentation improvements are welcome. Please read [CONTRIBUTING.md](./CONTRIBUTING.md) and review the [Code of Conduct](./CODE_OF_CONDUCT.md) and [Security Policy](./SECURITY.md).

---

## License

Copyright (c) 2026 [Muhammad Fiaz](mailto:contact@muhammadfiaz.com). Released under the [MIT License](./LICENSE).
