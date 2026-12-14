---
title: Introduction
description: Overview of PSTerminalUI design philosophy, native PowerShell architecture, and key terminal application use cases.
keywords:
  - PSTerminalUI introduction
  - PowerShell TUI overview
  - native PowerShell console framework
  - cross-platform PowerShell CLI UI
---

# Introduction

**PSTerminalUI** is a native PowerShell 7+ framework for creating rich, interactive terminal user interfaces (TUIs) without shipping compiled binaries or external third-party PowerShell runtime modules.

## Why Choose PSTerminalUI?

PowerShell scripts frequently manage complex cloud deployments, CI pipelines, local diagnostics, and developer tooling. Standard linear output (`Write-Host`, tables, and blocking prompts) makes multi-pane inspection, real-time scrolling, and interactive forms difficult to maintain.

PSTerminalUI brings modern UI engineering principles cleanly into PowerShell:

- **Immediate-Mode Frame Drawing**: Your `View` callback declares the current visual tree directly from state on every frame.
- **Model-Update-View Loop**: Clean separation between state updates, input handling, and screen painting.
- **Safe Resource Restoration**: Alternate screen, bracketed paste, mouse reporting, and cursor visibility are automatically restored in `finally` blocks and module unload hooks.
- **Unicode & Capability Awareness**: Respects grapheme cluster column widths (`Get-PSTerminalUIStringWidth`), `NO_COLOR`, and terminal color depth capabilities cleanly.

## Next Steps

- [Install PSTerminalUI](/guide/installation)
- [Build your first app in Quick Start](/guide/quick-start)
- [Explore the Framework Architecture](/guide/architecture)
