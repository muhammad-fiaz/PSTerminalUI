---
title: Quick Start
description: Build and run your first interactive PowerShell terminal application with PSTerminalUI in minutes.
keywords:
  - PSTerminalUI quick start
  - New-PSTerminalUIApplication
  - Start-PSTerminalUIApplication
  - PowerShell first TUI app
---

# Quick Start

This quick start guides you from importing `PSTerminalUI` to rendering a responsive interactive view with clean keyboard exit.

## Step 1: Import the Module

```powershell
Import-Module .\PSTerminalUI.psd1 -Force
```

## Step 2: Create and Run an Application

```powershell
$state = @{
    Count = 0
}

$app = New-PSTerminalUIApplication -Title 'Counter Quick Start' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) {
            return 'Quit'
        }
        if ($ev.Character -eq '+') { $st.Count++ }
        if ($ev.Character -eq '-') { $st.Count-- }
    }
} -View {
    param($frame, $st, $application)
    $block = New-PSTerminalUIBlock -Title ' Counter Demo ' -BottomTitle ' +/- to change | q to quit ' -BorderType Rounded
    $text = "Current Count: $($st.Count)`nWindow Size: $($frame.Area.Width)x$($frame.Area.Height)"
    $paragraph = New-PSTerminalUIParagraph -Text $text -Alignment Center -Wrap -Block $block
    $frame.RenderWidget($paragraph, $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
```

## What Happened?

1. `New-PSTerminalUIApplication` configured your state object, `Update` event reducer, and `View` renderer.
2. `Start-PSTerminalUIApplication` initialized `PsterminalUiConsoleBackend`, entered the alternate screen, hid the cursor, and ran the event/render loop cleanly.
3. Pressing `q` or `Escape` returned `'Quit'`, triggering graceful shutdown and terminal restoration.

## Headless Verification Tip

Pass a `PsterminalUiTestBackend` to run the same app without attaching to an interactive console:

```powershell
$backend = New-PSTerminalUITestBackend -Width 50 -Height 8
$backend.EnqueueEvent((New-PSTerminalUIKeyEvent -Character '+'))
$app.Backend = $backend
$app.MaxFrames = 2
Start-PSTerminalUIApplication -Application $app
Export-PSTerminalUIBufferText -Source $backend
```

- Deep dive into [Getting Started](/guide/getting-started) or [Application Lifecycle](/guide/application-lifecycle).
