# Contributing to PSTerminalUI

Welcome to **PSTerminalUI**! Thank you for helping make terminal UI development in PowerShell modern, modular, and enjoyable across Windows, Linux, and macOS.

## Contributing Philosophy

PSTerminalUI aims to remain **pure, pragmatic, well-tested native PowerShell**:

- Keep components modular, cleanly typed, and free of external runtime dependencies.
- Prioritize clarity, cross-platform correctness, and safe terminal cleanup over unnecessary complexity.
- Avoid red-tape bureaucracy-small, focused pull requests backed by tests and documentation are merged quickly.

## Prerequisites & Development Setup

- **PowerShell**: **7.4+**
- **Testing & Linting**:
  - `Pester` 5.5+ (`Install-Module -Name Pester -MinimumVersion 5.5.0 -Scope CurrentUser`)
  - `PSScriptAnalyzer` (`Install-Module -Name PSScriptAnalyzer -Scope CurrentUser`)
- **Documentation**: [Bun](https://bun.sh/) for building the VitePress site under `docs/`

Clone and load the module locally during development:

```powershell
git clone https://github.com/muhammad-fiaz/PSTerminalUI.git
cd PSTerminalUI
Import-Module .\PSTerminalUI.psd1 -Force
```

To verify `Get-Command -Module PSTerminalUI` and `Get-Help <CmdletName> -Full` reflect your latest changes, pass `-Force` whenever re-importing `.\PSTerminalUI.psd1`.

## Project Architecture & Module Boundaries

- `src/Core/` - Enumerations, spatial geometry (`PsterminalUiRect`, `PsterminalUiMargin`, `PsterminalUiPadding`), diagnostics queue, terminal capability resolution, `TypeRegistry`
- `src/Styling/` - Color representation and SGR mapping, incremental `PsterminalUiStyle`, glyph symbol sets, themes
- `src/Text/` - Unicode column-width engine, spans/lines/rich text, SGR ANSI parsing, word-wrap reflow
- `src/Rendering/` - Terminal cell, double-buffer cell store, diff comparison, frame lifecycle
- `src/Layout/` - Constraints, spacing, priority layout solver, bounded solution cache
- `src/Input/` - Key/Mouse/Resize/Paste events, VT/SGR parser, focus ring & modal trapping, console reader
- `src/Terminal/` - ANSI encoder, `PsterminalUiBackend` base, `PsterminalUiConsoleBackend`, headless `PsterminalUiTestBackend`
- `src/Application/` - Stateful containers, `PsterminalUiKeyMap`, `PsterminalUiApplication` event loop
- `src/Widgets/` - Organized widget families (`Basic/`, `Layout/`, `Interactive/`, `Display/`, `Overlay/`, `Navigation/`)
- `src/Public/` - Public approved `Verb-Noun` (`*-PSTerminalUI*`) cmdlets exported via `PSTerminalUI.psd1`
- `tests/` - Pester 5 unit/integration/smoke suites and benchmarks
- `examples/` - Categorized, beginner-friendly runnable examples using only the public API
- `docs/` - VitePress site and reference documentation

## Code Style & Naming Conventions

1. **Approved Verbs & Prefix**: All public cmdlets must use PowerShell approved verbs with singular nouns (`*-PSTerminalUI*`), `[CmdletBinding()]`, explicit parameter validation, and `[OutputType(...)]`.
2. **Strict Mode**: All modules run under `Set-StrictMode -Version Latest`. Never shadow a PowerShell class property name with a local variable inside class methods, guard hashtable accesses with `.ContainsKey()`, use `-ceq`/`-cne` for case-sensitive glyph comparisons, and initialize empty typed arrays via `[T[]]::new(0)` rather than pipeline unrolling (`= if (...) { @() }`).
3. **Encapsulated Terminal I/O**: Keep all raw ANSI/VT sequences inside `src/Terminal/` and `src/Input/`. Never scatter escape codes or `Write-Host` inside widgets or shared application logic.
4. **Module Exports**: Register new public cmdlets in `PSTerminalUI.psd1` (`FunctionsToExport`) and any new public classes or enums in `src/Core/TypeRegistry.ps1`.
5. **Independent Identity**: Do not include attributions to third-party projects or unimplemented placeholder code (`TODO`, `NotImplementedException`).

## Public API Documentation Requirements

Every exported function must include complete comment-based help covering:

- `.SYNOPSIS`
- `.DESCRIPTION`
- `.PARAMETER` *(for every declared parameter, noting defaults and valid constraints)*
- `.INPUTS`
- `.OUTPUTS`
- `.EXAMPLE`
- `.NOTES`
- `.LINK`

Verify changes with `Get-Help <CmdletName> -Full`. When adding or changing public commands, classes, or widgets, update the corresponding Markdown documentation under `docs/` and runnable demos under `examples/`.

## Testing & Cross-Platform Expectations

All behavioral changes and bug fixes must include regression tests using `PsterminalUiTestBackend` under `tests/` so they run cleanly headless on **Windows, Linux, and macOS** without a live interactive TTY:

```powershell
# Validate manifest & import
Test-ModuleManifest .\PSTerminalUI.psd1 -ErrorAction Stop
Import-Module .\PSTerminalUI.psd1 -Force -ErrorAction Stop

# Run PSScriptAnalyzer
Invoke-ScriptAnalyzer -Path .\PSTerminalUI.psd1, .\PSTerminalUI.psm1, .\src -Recurse -Settings .\PSScriptAnalyzerSettings.psd1

# Execute full Pester suite (Unit + Integration + Example Smoke Tests)
Invoke-Pester -Path .\tests -Output Detailed
```

Build the VitePress documentation locally if docs were touched:

```bash
cd docs
bun install
bun run docs:build
```

## Bug Reports, Feature Proposals & Pull Requests

- **Bugs**: Use [`.github/ISSUE_TEMPLATE/01-bug-report.yml`](./.github/ISSUE_TEMPLATE/01-bug-report.yml) and include `$PSVersionTable.PSVersion`, `Get-PSTerminalUICapability`, terminal emulator details, and a minimal `PsterminalUiTestBackend` reproducer when possible.
- **Features**: Use [`.github/ISSUE_TEMPLATE/02-feature-request.yml`](./.github/ISSUE_TEMPLATE/02-feature-request.yml) explaining the developer use case before proposing `Verb-PSTerminalUI*` APIs.
- **Documentation Issues**: Use [`.github/ISSUE_TEMPLATE/03-documentation.yml`](./.github/ISSUE_TEMPLATE/03-documentation.yml) to report broken links, unclear guides, or incorrect examples.
- **Questions & Support**: Start with [GitHub Discussions](https://github.com/muhammad-fiaz/PSTerminalUI/discussions) for general Q&A, or use [`.github/ISSUE_TEMPLATE/04-question.yml`](./.github/ISSUE_TEMPLATE/04-question.yml) for reproducible help requests.
- **Issue Types, Labels & Priority**: Issue forms automatically set the native GitHub Issue Type (`Bug`, `Feature`, or `Task` where applicable) and an initial topic label (`bug`, `enhancement`, `documentation`, or `question`). Contributors do not need to set priority fields; maintainers set or adjust GitHub's native **Priority** issue field (`Urgent`, `High`, `Medium`, `Low`) after triage.
- **Pull Requests**:
  - Keep changes scoped logically with clear commit messages following Conventional Commits (e.g., `feat(widgets): add wrap option to Table`, `fix(buffer): handle wide glyph overwrite`, `docs(guide): clarify Inline viewport`).
  - Complete the checklist in [`.github/pull_request_template.md`](./.github/pull_request_template.md).
  - Expect maintainers to check strict-mode safety, Unicode display width handling, exception-safe terminal cleanup, and help/documentation parity.

## License & Contribution Terms

By submitting a pull request to PSTerminalUI, you agree that your contributions will be licensed under the repository's [MIT License](./LICENSE).

## Release & PowerShell Gallery Publishing

PSTerminalUI is published to the official PowerShell Gallery automatically via [`.github/workflows/publish.yml`](./.github/workflows/publish.yml) whenever a GitHub Release is published:

1. Update `ModuleVersion` in `PSTerminalUI.psd1` and commit/push to `main`.
2. Ensure the `PSGALLERY_API_KEY` secret is configured in GitHub repository settings.
3. Publish a GitHub Release with a semantic version tag matching `ModuleVersion` (both `1.0.0` and `v1.0.0` formats are supported).
4. The workflow validates the tag, manifest, module import, Pester suite, and PSScriptAnalyzer rules before running `Publish-Module` against PowerShell Gallery. Published Gallery versions are immutable and cannot be overwritten.
