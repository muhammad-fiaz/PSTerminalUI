---
title: Installation
description: Requirements and instructions for installing and importing the PSTerminalUI PowerShell module across Windows, Linux, and macOS.
keywords:
  - install PSTerminalUI
  - PowerShell module import
  - PSTerminalUI.psd1 setup
  - PowerShell 7.4 prerequisites
---

# Installation

## Requirements

| Requirement | Supported Version / Target |
| --- | --- |
| **PowerShell** | PowerShell **7.4 or later** |
| **Operating Systems** | Windows, Linux, macOS |
| **External Runtime Dependencies** | None (pure PowerShell 7+ & .NET BCL) |

Check your installed PowerShell runtime with:

```powershell
$PSVersionTable.PSVersion
```

## Method 1: PowerShell Gallery (Recommended)

Install the stable release directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/PSTerminalUI):

```powershell
Install-Module -Name PSTerminalUI -Scope CurrentUser
Import-Module PSTerminalUI
```

## Method 2: Latest Development / Beta Build (GitHub)

Clone the `main` branch and import the module manifest directly:

```powershell
git clone https://github.com/muhammad-fiaz/PSTerminalUI.git
cd PSTerminalUI
Import-Module .\PSTerminalUI.psd1 -Force
```

Verify that exported commands and classes loaded cleanly:

```powershell
Get-Command -Module PSTerminalUI
```

## Installing Locally on `$env:PSModulePath`

To import `PSTerminalUI` by module name from any working directory, copy the repository folder (`PSTerminalUI.psd1`, `PSTerminalUI.psm1`, and `src/`) into one of the module paths shown by:

```powershell
$env:PSModulePath -split [System.IO.Path]::PathSeparator
```

Then import normally anywhere in PowerShell:

```powershell
Import-Module PSTerminalUI
```

## Development & Testing Tools *(Optional)*

```powershell
Install-Module -Name Pester -MinimumVersion 5.5.0 -Scope CurrentUser
Install-Module -Name PSScriptAnalyzer -Scope CurrentUser
```

- Continue to [Quick Start](/guide/quick-start)
