<#
.SYNOPSIS
    Minimal "Hello World" application using PSTerminalUI's public API.
.DESCRIPTION
    Demonstrates importing the PSTerminalUI module, initializing a terminal application with
    New-PSTerminalUIApplication, rendering a bordered paragraph widget on each frame, handling the
    'q' or Escape key to exit cleanly, and restoring terminal state automatically on exit.
    Expected Result: A rounded centered box displaying "Hello from PSTerminalUI!" and current dimensions.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/quick-start
#>
[CmdletBinding()]
param(
    # Optional custom backend (for example New-PSTerminalUITestBackend for automated headless runs).
    [Parameter()]
    [object]$Backend,

    # Maximum frames to render before stopping (0 runs interactively until the user exits).
    [Parameter()]
    [int]$MaxFrames = 0
)

# 1. Load PSTerminalUI: use the local repository manifest during development, or an installed module.
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$manifestPath = Join-Path $repoRoot 'PSTerminalUI.psd1'
if (-not (Get-Module -Name 'PSTerminalUI')) {
    if (Test-Path -LiteralPath $manifestPath) {
        Import-Module -Name $manifestPath -ErrorAction Stop
    }
    else {
        Import-Module -Name 'PSTerminalUI' -ErrorAction Stop
    }
}

# 2. Define the application using Model (State), Update (event handler), and View (render scriptblock).
$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Hello World' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    # Returning 'Quit' from Update tells Start-PSTerminalUIApplication to stop gracefully and restore the screen.
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    # Blocks draw chrome (borders and titles) around widgets; Paragraph draws multi-line aligned text inside.
    $borderStyle = New-PSTerminalUIStyle -Foreground Cyan -Bold
    $block = New-PSTerminalUIBlock -Title ' Hello PSTerminalUI ' -BottomTitle ' q / Esc: Exit ' -BorderType Rounded -TitleAlignment Center -BorderStyle $borderStyle
    $greeting = New-PSTerminalUIParagraph `
        -Text "Hello from PSTerminalUI!`nBuild interactive terminal UIs natively in PowerShell.`nViewport size: $($frame.Area.Width)x$($frame.Area.Height)" `
        -Alignment Center `
        -Wrap `
        -Block $block

    $frame.RenderWidget($greeting, $frame.Area)
}

# 3. Start the event loop. Terminal state (cursor visibility, alt-screen) is always restored in finally.
Start-PSTerminalUIApplication -Application $app
