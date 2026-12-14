---
title: Testing with TestBackend
description: Deterministic unit and integration testing with Pester 5, PSScriptAnalyzer, and PstuiTestBackend.
keywords:
  - Pester PSTUI testing
  - New-PSTUITestBackend
  - Export-PSTUIBufferText
  - PSScriptAnalyzer PowerShell
---

# Testing with TestBackend

PSTUI ships `PstuiTestBackend` so every widget, input handler, resize transition, and exception recovery test runs deterministically without attaching to an interactive console window.

## Writing a Component Test in Pester

```powershell
Import-Module .\PSTUI.psd1 -Force

$backend = New-PSTUITestBackend -Width 40 -Height 6
$backend.EnqueueEvent((New-PSTUIKeyEvent -Character 'q'))

$app = New-PSTUIApplication -Backend $backend -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and $ev.Character -eq 'q') { return 'Quit' }
} -View {
    param($frame)
    $frame.RenderWidget((New-PSTUITextWidget -Text 'Verified Output'), $frame.Area)
}

Start-PSTUIApplication -Application $app
$screen = Export-PSTUIBufferText -Source $backend
# Assert screen contains 'Verified Output' and $backend.IsInitialized -eq $false
```

## Running Project Quality Gates

```powershell
Test-ModuleManifest .\PSTUI.psd1
Invoke-ScriptAnalyzer -Path .\PSTUI.psd1, .\PSTUI.psm1, .\src, .\examples -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
Invoke-Pester -Path .\tests -Output Detailed
```
