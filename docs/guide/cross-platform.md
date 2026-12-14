---
title: Cross-Platform Support
description: Platform compatibility across Windows, Linux, and macOS PowerShell 7.4+ terminals, capability detection, and known limitations.
keywords:
  - cross-platform PowerShell TUI
  - Windows Terminal Linux macOS
  - Get-PSTerminalUICapability
  - NO_COLOR fallback
---

# Cross-Platform Support

PSTerminalUI targets **PowerShell 7.4+** across **Windows**, **Linux**, and **macOS** using standard `.NET` console primitives and ANSI/VT escape sequences.

## Capability Resolution (`Get-PSTerminalUICapability`)

PSTerminalUI inspects environment signals safely at initialization without mutating user settings permanently:

- `NO_COLOR` - Disables SGR color emission (`ColorDepth = None`) while keeping clean structural borders and text.
- `COLORTERM=truecolor|24bit` - Enables 24-bit RGB output.
- `TERM_PROGRAM=Apple_Terminal` - Automatically limits color depth to 256-indexed (`Ansi256`) where TrueColor is unsupported.
- `TERM=dumb` or redirected stdin/stdout - Reports non-interactive/plain mode transparently (`Test-PSTerminalUICapability`).

## Tested & Intended Environments

| Platform | Verification Status |
| --- | --- |
| **Windows** (`pwsh 7.7.1`, Windows Terminal / ConPTY) | Locally verified across full Pester unit, integration, and example suites |
| **Linux** (`ubuntu-latest`, `pwsh`) | Automated CI workflow configured using headless `PsterminalUiTestBackend` |
| **macOS** (`macos-latest`, `pwsh`) | Automated CI workflow configured; interactive visual testing on physical macOS hardware remains unverified in CI |

> Live interactive console execution over `PsterminalUiConsoleBackend` requires an interactive, non-redirected TTY (`![Console]::IsInputRedirected` and `![Console]::IsOutputRedirected`).
