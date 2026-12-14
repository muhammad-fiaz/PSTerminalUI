---
title: Contributing
description: Development setup, architectural rules, strict-mode guidelines, testing standards, and pull request workflow for PSTerminalUI contributors.
keywords:
  - contribute to PSTerminalUI
  - PowerShell open source contribution
  - PSScriptAnalyzer rules PSTerminalUI
  - Pester contribution guide
---

# Contributing

Contributions of widgets, bug fixes, tests, examples, and documentation improvements are welcome.

## Development Workflow

```powershell
git clone https://github.com/muhammad-fiaz/PSTerminalUI.git
cd PSTerminalUI
Import-Module .\PSTerminalUI.psd1 -Force
Invoke-Pester -Path .\tests -Output Detailed
```

## Engineering Standards

1. Write pure native PowerShell 7.4+ and standard .NET BCL APIs with zero runtime module dependencies.
2. Keep raw VT escape emission isolated inside `src/Terminal/` and `src/Input/`.
3. Maintain 100% comment-based help completeness (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.INPUTS`, `.OUTPUTS`, `.EXAMPLE`, `.NOTES`, `.LINK`) on every public cmdlet.
4. Add regression tests in `tests/` using `PsterminalUiTestBackend`.

See the full [`CONTRIBUTING.md`](https://github.com/muhammad-fiaz/PSTerminalUI/blob/main/CONTRIBUTING.md) in the repository root for pull request checklists and Conventional Commits conventions.
