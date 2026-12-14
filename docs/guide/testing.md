---
title: Testing with TestBackend
description: Deterministic unit and integration testing with Pester 5, PSScriptAnalyzer, and PsterminalUiTestBackend.
keywords:
  - Pester PSTerminalUI testing
  - New-PSTerminalUITestBackend
  - Export-PSTerminalUIBufferText
  - PSScriptAnalyzer PowerShell
---

# Testing with TestBackend

PSTerminalUI ships `PsterminalUiTestBackend` so every widget, input handler, resize transition, and exception recovery test runs deterministically without attaching to an interactive console window.

## Writing a Component Test in Pester

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$backend = New-PSTerminalUITestBackend -Width 40 -Height 6
$backend.EnqueueEvent((New-PSTerminalUIKeyEvent -Character 'q'))

$app = New-PSTerminalUIApplication -Backend $backend -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and $ev.Character -eq 'q') { return 'Quit' }
} -View {
    param($frame)
    $frame.RenderWidget((New-PSTerminalUITextWidget -Text 'Verified Output'), $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
$screen = Export-PSTerminalUIBufferText -Source $backend
# Assert screen contains 'Verified Output' and $backend.IsInitialized -eq $false
```

## Running Project Quality Gates

```powershell
Test-ModuleManifest .\PSTerminalUI.psd1
Invoke-ScriptAnalyzer -Path .\PSTerminalUI.psd1, .\PSTerminalUI.psm1, .\src, .\examples -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
Invoke-Pester -Path .\tests -Output Detailed
```
