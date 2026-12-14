<div align="center">

<img width="800" alt="PSTerminalUI Interactive Terminal UI Showcase" src="https://github.com/user-attachments/assets/70fb4c56-fbdd-409d-a9e2-26a960092a79" />

# PSTerminalUI

<a href="https://muhammad-fiaz.github.io/PSTerminalUI/"><img src="https://img.shields.io/badge/Docs-muhammad--fiaz.github.io%2FPSTerminalUI-0ea5e9?style=flat-square&logo=vitepress&logoColor=white" alt="Documentation"></a>
<a href="https://github.com/PowerShell/PowerShell"><img src="https://img.shields.io/badge/PowerShell-7.4%2B-5391FE?style=flat-square&logo=powershell&logoColor=white" alt="PowerShell 7.4+"></a>
<a href="https://github.com/muhammad-fiaz/PSTerminalUI"><img src="https://img.shields.io/github/stars/muhammad-fiaz/PSTerminalUI?style=flat-square" alt="GitHub stars"></a>
<a href="https://github.com/muhammad-fiaz/PSTerminalUI/issues"><img src="https://img.shields.io/github/issues/muhammad-fiaz/PSTerminalUI?style=flat-square" alt="GitHub issues"></a>
<a href="https://github.com/muhammad-fiaz/PSTerminalUI/pulls"><img src="https://img.shields.io/github/issues-pr/muhammad-fiaz/PSTerminalUI?style=flat-square" alt="GitHub pull requests"></a>
<a href="https://github.com/muhammad-fiaz/PSTerminalUI"><img src="https://img.shields.io/github/last-commit/muhammad-fiaz/PSTerminalUI?style=flat-square" alt="GitHub last commit"></a>
<a href="./LICENSE"><img src="https://img.shields.io/github/license/muhammad-fiaz/PSTerminalUI?style=flat-square" alt="License"></a>
<a href="https://github.com/muhammad-fiaz/PSTerminalUI/actions/workflows/ci.yml"><img src="https://github.com/muhammad-fiaz/PSTerminalUI/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
<a href="https://github.com/muhammad-fiaz/PSTerminalUI/actions/workflows/docs.yml"><img src="https://github.com/muhammad-fiaz/PSTerminalUI/actions/workflows/docs.yml/badge.svg" alt="Docs Build"></a>
<img src="https://img.shields.io/badge/Platforms-Windows%20%7C%20Linux%20%7C%20macOS-475569?style=flat-square" alt="Supported Platforms">
<a href="https://github.com/muhammad-fiaz/PSTerminalUI/releases/latest"><img src="https://img.shields.io/github/v/release/muhammad-fiaz/PSTerminalUI?label=Latest%20Release&style=flat-square" alt="Latest Release"></a>
<a href="https://pay.muhammadfiaz.com"><img src="https://img.shields.io/badge/Sponsor-pay.muhammadfiaz.com-2563eb?style=flat-square" alt="Sponsor"></a>
<a href="https://github.com/sponsors/muhammad-fiaz"><img src="https://img.shields.io/badge/Sponsor-GitHub-ea4aaa?style=flat-square&logo=githubsponsors" alt="GitHub Sponsors"></a>
<img src="https://visitor-badge.laobi.icu/badge?page_id=muhammad-fiaz.PSTerminalUI" alt="Visitors">

<p><em>Build beautiful, interactive terminal applications with PowerShell.</em></p>

<b><a href="https://muhammad-fiaz.github.io/PSTerminalUI/">Documentation</a> |
<a href="https://muhammad-fiaz.github.io/PSTerminalUI/api/">API Reference</a> |
<a href="#quick-start">Quick Start</a> |
<a href="CONTRIBUTING.md">Contributing</a></b>

</div>

**PSTerminalUI** is a modern, modular PowerShell framework for building interactive, responsive terminal applications with reusable widgets, constraint-based layouts, customizable styling, event handling, state management, and differential rendering across Windows, Linux, and macOS.

> [!TIP]
> If you build with PSTerminalUI, make sure to give it a star on GitHub.

---

<details>
<summary><strong>Table of Contents</strong> (click to expand)</summary>

- [Why Use PSTerminalUI?](#why-use-psterminalui)
- [Features](#features)
- [Prerequisites and Supported Platforms](#prerequisites-and-supported-platforms)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Examples](#examples)
- [Testing and Benchmarks](#testing-and-benchmarks)
- [Contributing](#contributing)
- [License](#license)

</details>

---

## Why Use PSTerminalUI?

**One native PowerShell framework for interactive terminal applications.**

- **Native PowerShell Development**: Idiomatic `Verb-Noun` public cmdlets with `[CmdletBinding()]`, pipeline support, strict validation, and discoverable `Get-Help` pages without leaving PowerShell.
- **Cross-Platform Terminal Support**: Built directly on cross-platform .NET `System.Console` and ANSI/VT streams, adapting between Windows Terminal/ConPTY, modern Linux VTE/xterm terminals, and macOS iTerm2/Terminal.app.
- **Zero External Runtime Dependencies**: Ships purely with PowerShell 7+ scripts and standard .NET BCL APIs, with no native binaries or mandatory third-party modules.
- **Composable Layout Engine**: Dynamically recalculates proportions when terminal sizes change using fixed lengths, percentages, ratios, minimum/maximum bounds, weighted fill constraints, and spacing gaps.
- **Rich Widget Library**: Modular interactive, layout, telemetry, overlay, and scrollable widgets ready to assemble dashboards, forms, menus, wizards, and monitors.
- **State and Event Isolation**: Deterministic Model / Update / View application loops paired with focus rings, modal focus traps, and keyboard/mouse bindings without global namespace pollution.
- **Efficient Differential Rendering**: Compares successive off-screen cell buffers and emits minimal batched SGR style changes and cursor movements.
- **Deterministic Headless Testing**: Built-in `PsterminalUiTestBackend` records cell buffers, rendered text lines, cursor coordinates, and encoded ANSI sequences for unit and integration testing in CI.

> [!NOTE]
> **Contributions are welcome!** Bug reports, feature requests, documentation improvements, and pull requests are appreciated.

---

<details id="features">
<summary><strong>Features</strong> (click to expand)</summary>

<br>

| Category | Capabilities |
| --- | --- |
| **Core Framework** | Modular `PSTerminalUI.psd1` / `PSTerminalUI.psm1` architecture, diagnostics queue, automatic `PsterminalUi*` type exports, strict-mode compliant |
| **Rendering** | Double-buffered `PsterminalUiTerminal`, cell buffer diffing, deferred cursor tracking, viewport clipping, `Fullscreen` / `Inline` / `Fixed` modes |
| **Layout** | Constraint priority solver (`Min`, `Max`, `Length`, `Percentage`, `Ratio`, `Fill`), 7 `PsterminalUiFlex` modes, margins, padding, gaps, LRU cache |
| **Widgets** | **Basic**: `Block`, `TextWidget`, `Paragraph`, `Spacer`, `Separator`, `Clear`<br>**Layout**: `Container`, `Panel`, `Row`, `Column`, `Grid`, `Flex`, `Stack`<br>**Interactive**: `Button`, `TextInput`, `TextArea`, `Checkbox`, `Radio`, `Select`, `Dropdown`, `List`, `Table`, `Tabs`, `Menu`<br>**Display**: `ProgressBar`, `Gauge`, `Sparkline`, `BarChart`, `Chart` (Braille 2x4), `Spinner`, `Status`, `Badge`, `Breadcrumb`<br>**Overlay & Navigation**: `Popup`, `Modal`, `Dialog`, `Tooltip`, `Notification`, `Scrollbar`, `Viewport` |
| **Styling** | 24-bit `#RRGGBB`/`rgb()` TrueColor, 256-indexed, and 16 named palettes; Bold/Dim/Italic/Underlined/Reversed/CrossedOut modifiers; `Default`, `Dark`, `Light`, `HighContrast` themes + custom semantic themes |
| **Input** | ANSI CSI/SS3 keyboard sequence parser (`F1`-`F12`, modifiers), bracketed paste events, SGR mouse press/drag/scroll coordinates, configurable `PsterminalUiKeyMap` |
| **State Management** | Explicit application state objects, stateful containers (`PsterminalUiListState`, `PsterminalUiTableState`, `PsterminalUiTextInputState`, `PsterminalUiTextAreaState`, `PsterminalUiDropdownState`, `PsterminalUiScrollbarState`, `PsterminalUiViewportState`) |
| **Terminal Backends** | `PsterminalUiConsoleBackend` for live interactive TTYs (alt screen, cursor hide/restore, `OnRemove`/Ctrl+C cleanup) and `PsterminalUiTestBackend` for deterministic tests |
| **Unicode** | Grapheme cluster segmentation, CJK wide characters, zero-width combining marks, VS16 uncertain-width clearing, SGR ANSI-to-RichText parsing |
| **Cross-Platform** | Capability resolution (`NO_COLOR`, `COLORTERM`, `TERM_PROGRAM`, `TERM`), safe console size/stream guards, Terminal.app 256-color cap |
| **Testing** | Pester 5 unit, integration, backend, unicode, layout, widget, and example smoke suites; PSScriptAnalyzer static rules |
| **Extensibility** | Implement custom widgets via `[PsterminalUiWidget]` subclasses or objects providing a `Render($area, $buffer)` method |

</details>

---

<details id="prerequisites-and-supported-platforms">
<summary><strong>Prerequisites and Supported Platforms</strong> (click to expand)</summary>

<br>

### Prerequisites

| Requirement | Version | Notes |
| --- | --- | --- |
| **PowerShell** | **7.4+** | Cross-platform PowerShell Core edition |
| **Terminal** | ANSI/VT-compatible | Or headless `PsterminalUiTestBackend` for CI/tests |
| **Dev Tools** *(optional)* | `Pester` 5.5+, `PSScriptAnalyzer`, `Bun` | Only needed for contributors and docs builds |

> [!IMPORTANT]
> **PowerShell 7.4 or higher is required.** Windows PowerShell 5.1 is not supported.

### Supported Platforms

| Operating System | Runtime Target | Status & Notes |
| --- | --- | --- |
| **Windows** | PowerShell 7.4+ | Verified on Windows Terminal / ConPTY and GitHub Actions (`windows-latest`) |
| **Linux** | PowerShell 7.4+ | Verified via GitHub Actions (`ubuntu-latest`) using `PsterminalUiTestBackend` |
| **macOS** | PowerShell 7.4+ | Verified via GitHub Actions (`macos-latest`; caps Apple Terminal.app to 256 colors) |

> [!NOTE]
> Automated CI runs the full Pester and PSScriptAnalyzer suite across Windows, Linux, and macOS on every push and pull request to `main`.

</details>

---

## Installation

### Method 1: PowerShell Gallery (Recommended)

```powershell
Install-Module -Name PSTerminalUI -Scope CurrentUser
Import-Module PSTerminalUI
```

> [!NOTE]
> Full documentation is hosted at [https://muhammad-fiaz.github.io/PSTerminalUI/](https://muhammad-fiaz.github.io/PSTerminalUI/).

<details>
<summary><strong>Method 2: Latest Development Build (GitHub)</strong> (click to expand)</summary>

Clone the latest development build from the `main` branch and import the module manifest directly:

```powershell
git clone https://github.com/muhammad-fiaz/PSTerminalUI.git
cd PSTerminalUI
Import-Module .\PSTerminalUI.psd1 -Force
```

</details>

<details>
<summary><strong>Method 3: Local Module Path Installation</strong> (click to expand)</summary>

Copy `PSTerminalUI.psd1`, `PSTerminalUI.psm1`, and `src/` into any directory listed in `$env:PSModulePath`:

```powershell
# Inspect available module paths on your system
$env:PSModulePath -split [System.IO.Path]::PathSeparator
```

</details>

---

## Quick Start

Create a clean interactive PSTerminalUI application using exported cmdlets:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$app = New-PSTerminalUIApplication -Title 'Quick Start' -Update {
    param($state, $event, $application)
    # Return 'Quit' to stop cleanly and restore the user's terminal
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $block = New-PSTerminalUIBlock `
        -Title ' PSTerminalUI Quick Start ' `
        -BottomTitle ' Press q or Esc to quit ' `
        -BorderType Rounded `
        -TitleAlignment Center

    $content = New-PSTerminalUIParagraph `
        -Text "Hello from PSTerminalUI!`nViewport: $($frame.Area.Width)x$($frame.Area.Height)" `
        -Alignment Center `
        -Wrap `
        -Block $block

    $frame.RenderWidget($content, $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
```

---

<details id="examples">
<summary><strong>Examples</strong> (click to expand)</summary>

<br>

Explore 66 categorized, beginner-friendly runnable examples in [`examples/README.md`](./examples/README.md):

- [`examples/basic/`](./examples/basic/) - Hello World, text spans, colors, borders, panels
- [`examples/layouts/`](./examples/layouts/) - Horizontal, vertical, Grid, Flex, nested, and responsive breakpoints
- [`examples/widgets/`](./examples/widgets/) - Individual interactive, display, overlay, and scrolling widget demos
- [`examples/interaction/`](./examples/interaction/) - Keyboard, SGR mouse, focus cycling, form validation, menus
- [`examples/styling/`](./examples/styling/) - Custom themes, dynamic theme switching, modifiers, border flags
- [`examples/advanced/`](./examples/advanced/) - Custom widgets, buffer rendering, wide Unicode, 500-row tables, cleanup
- [`examples/applications/`](./examples/applications/) - Complete sample TUI apps (`system-dashboard.ps1`, `task-manager.ps1`, `file-browser.ps1`, `process-monitor.ps1`, `interactive-calculator.ps1`, `developer-dashboard.ps1`, `form-builder.ps1`, `terminal-notes.ps1`)

</details>

---

<details id="testing-and-benchmarks">
<summary><strong>Testing, Quality Assurance & Benchmarks</strong> (click to expand)</summary>

<br>

```powershell
# 1. Validate manifest and import
Test-ModuleManifest .\PSTerminalUI.psd1 -ErrorAction Stop
Import-Module .\PSTerminalUI.psd1 -Force -ErrorAction Stop

# 2. Discover exported commands and check comment-based help
Get-Command -Module PSTerminalUI
Get-Help New-PSTerminalUIApplication -Full

# 3. Static analysis via PSScriptAnalyzer
Invoke-ScriptAnalyzer -Path .\PSTerminalUI.psd1, .\PSTerminalUI.psm1, .\src -Recurse -Settings .\PSScriptAnalyzerSettings.psd1

# 4. Run all Pester unit, integration, and example smoke tests
Invoke-Pester -Path .\tests -Output Detailed

# 5. Measure rendering & layout throughput
pwsh -NoProfile -File .\tests\Benchmarks\RenderBenchmark.ps1 -Iterations 50
```

### Benchmark Smoke Results (`RenderBenchmark.ps1 -Iterations 10`, Windows PowerShell 7.7.1)

| Benchmark | Mean Latency | Throughput |
| --- | :---: | :---: |
| `Buffer SetStringN ASCII (120x40)` | `40.11 ms` | `24.90 ops/s` |
| `Buffer Diff 0% dirty (120x40)` | `103.83 ms` | `9.60 ops/s` |
| `Buffer Diff + ANSI 10% dirty (120x40)` | `156.51 ms` | `6.40 ops/s` |
| `Layout Split (Uncached)` | `0.82 ms` | `1213.60 ops/s` |
| `Layout Split (Cached)` | `0.16 ms` | `6102.80 ops/s` |
| `Full Composite Dashboard Render (120x40)` | `344.12 ms` | `2.90 ops/s` |

</details>

---

## Contributing

Contributions, bug reports, feature suggestions, and documentation improvements are welcome! Please:

1. Read [CONTRIBUTING.md](./CONTRIBUTING.md)
2. Review the [Code of Conduct](./CODE_OF_CONDUCT.md) and [Security Policy](./SECURITY.md)
3. Ensure all Pester tests pass: `Invoke-Pester -Path .\tests -Output Detailed`
4. Ensure PSScriptAnalyzer passes with zero blocking issues
5. Submit a pull request

---

## License

Copyright (c) 2026 [Muhammad Fiaz](https://github.com/muhammad-fiaz). Released under the [MIT License](./LICENSE).
