#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    $script:RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $script:ExamplesDir = Join-Path $script:RepoRoot 'examples'
}

Describe 'Categorized PSTerminalUI Examples Smoke Suite' {
    $cases = @(
        @{ RelPath = 'basic\hello-world.ps1'; Expect = 'Hello from PSTerminalUI!' },
        @{ RelPath = 'basic\text-and-styles.ps1'; Expect = 'PSTerminalUI' },
        @{ RelPath = 'basic\colors-and-modifiers.ps1'; Expect = 'Colors & Modifiers' },
        @{ RelPath = 'basic\borders-and-separators.ps1'; Expect = 'Section Divider' },
        @{ RelPath = 'basic\panels-and-containers.ps1'; Expect = 'Status Card' },
        @{ RelPath = 'layouts\horizontal-layout.ps1'; Expect = 'Navigation' },
        @{ RelPath = 'layouts\vertical-layout.ps1'; Expect = 'Top Header' },
        @{ RelPath = 'layouts\grid-layout.ps1'; Expect = 'Metric A' },
        @{ RelPath = 'layouts\flex-layout.ps1'; Expect = 'Flex: SpaceBetween' },
        @{ RelPath = 'layouts\nested-layout.ps1'; Expect = 'Sidebar' },
        @{ RelPath = 'layouts\responsive-layout.ps1'; Expect = 'Mode: Wide' },
        @{ RelPath = 'layouts\padding-and-spacing.ps1'; Expect = 'Tight' },
        @{ RelPath = 'layouts\alignment-and-sizing.ps1'; Expect = 'Center' },
        @{ RelPath = 'styling\custom-themes.ps1'; Expect = 'Theme: Ocean' },
        @{ RelPath = 'styling\theme-switching.ps1'; Expect = 'Active Preset: Dark' },
        @{ RelPath = 'styling\foreground-background-colors.ps1'; Expect = 'Detected Color Depth' },
        @{ RelPath = 'styling\text-modifiers.ps1'; Expect = 'Base: Bold Cyan' },
        @{ RelPath = 'styling\custom-borders.ps1'; Expect = 'Dashed Border' },
        @{ RelPath = 'widgets\text.ps1'; Expect = 'Center-Aligned Text' },
        @{ RelPath = 'widgets\paragraph.ps1'; Expect = 'Paragraph' },
        @{ RelPath = 'widgets\button.ps1'; Expect = 'Increment Counter' },
        @{ RelPath = 'widgets\text-input.ps1'; Expect = 'Search Query' },
        @{ RelPath = 'widgets\text-area.ps1'; Expect = 'Welcome to PSTerminalUI TextArea' },
        @{ RelPath = 'widgets\checkbox.ps1'; Expect = 'Enable Diagnostic Telemetry' },
        @{ RelPath = 'widgets\radio-group.ps1'; Expect = 'Development' },
        @{ RelPath = 'widgets\select.ps1'; Expect = 'US-East' },
        @{ RelPath = 'widgets\dropdown.ps1'; Expect = 'Current: Windows' },
        @{ RelPath = 'widgets\list.ps1'; Expect = 'Task Entry #1' },
        @{ RelPath = 'widgets\table.ps1'; Expect = 'api-gateway' },
        @{ RelPath = 'widgets\tabs.ps1'; Expect = 'Overview Panel' },
        @{ RelPath = 'widgets\menu.ps1'; Expect = 'Command Menu' },
        @{ RelPath = 'widgets\progress-bar.ps1'; Expect = 'Downloading' },
        @{ RelPath = 'widgets\gauge.ps1'; Expect = 'Disk Capacity' },
        @{ RelPath = 'widgets\sparkline.ps1'; Expect = 'Request Rate Sparkline' },
        @{ RelPath = 'widgets\bar-chart.ps1'; Expect = 'Win' },
        @{ RelPath = 'widgets\chart.ps1'; Expect = 'Braille Series Chart' },
        @{ RelPath = 'widgets\spinner.ps1'; Expect = 'Syncing modules' },
        @{ RelPath = 'widgets\status-and-badge.ps1'; Expect = 'v0.1.0 RELEASE' },
        @{ RelPath = 'widgets\breadcrumb.ps1'; Expect = 'Workspace > Cluster' },
        @{ RelPath = 'widgets\dialog-and-modal.ps1'; Expect = 'Confirm Restart' },
        @{ RelPath = 'widgets\notifications.ps1'; Expect = 'Hover Target' },
        @{ RelPath = 'widgets\scrollable-content.ps1'; Expect = 'Log Line #01' },
        @{ RelPath = 'interaction\keyboard-input.ps1'; Expect = 'Keyboard Event Inspector' },
        @{ RelPath = 'interaction\mouse-input.ps1'; Expect = 'Click Target' },
        @{ RelPath = 'interaction\focus-navigation.ps1'; Expect = 'Enable Caching' },
        @{ RelPath = 'interaction\application-state.ps1'; Expect = 'Counter State' },
        @{ RelPath = 'interaction\event-handling.ps1'; Expect = 'Event Routing Log' },
        @{ RelPath = 'interaction\form-validation.ps1'; Expect = 'Username' },
        @{ RelPath = 'interaction\interactive-menu.ps1'; Expect = 'Inspect Capabilities' },
        @{ RelPath = 'advanced\custom-widget.ps1'; Expect = 'Weekly Intensity Heatmap' },
        @{ RelPath = 'advanced\custom-layout.ps1'; Expect = 'Hero Canvas' },
        @{ RelPath = 'advanced\custom-rendering.ps1'; Expect = 'Rendered directly to Frame.Buffer' },
        @{ RelPath = 'advanced\terminal-resize.ps1'; Expect = 'Live Viewport: 100x30' },
        @{ RelPath = 'advanced\unicode-and-wide-characters.ps1'; Expect = 'Grapheme & Column Width' },
        @{ RelPath = 'advanced\large-data-table.ps1'; Expect = 'item-001' },
        @{ RelPath = 'advanced\multiple-panels.ps1'; Expect = 'Pane P1' },
        @{ RelPath = 'advanced\application-lifecycle.ps1'; Expect = 'Inline Viewport Lifecycle: Running' },
        @{ RelPath = 'advanced\error-handling-and-cleanup.ps1'; Expect = 'Safe Error Recovery' },
        @{ RelPath = 'applications\system-dashboard.ps1'; Expect = 'Process Memory' },
        @{ RelPath = 'applications\task-manager.ps1'; Expect = 'Review PSTerminalUI rendering tests' },
        @{ RelPath = 'applications\file-browser.ps1'; Expect = 'Metadata & Preview' },
        @{ RelPath = 'applications\process-monitor.ps1'; Expect = 'Process Monitor' },
        @{ RelPath = 'applications\interactive-calculator.ps1'; Expect = 'Result: 42' },
        @{ RelPath = 'applications\developer-dashboard.ps1'; Expect = 'Workspace Root' },
        @{ RelPath = 'applications\form-builder.ps1'; Expect = 'MyTerminalApp' },
        @{ RelPath = 'applications\terminal-notes.ps1'; Expect = 'Architecture Notes' }
    )

    It 'Executes <RelPath> cleanly against TestBackend and restores state' -ForEach $cases {
        $fullPath = Join-Path $script:ExamplesDir ($RelPath.Replace('\', [System.IO.Path]::DirectorySeparatorChar))
        Test-Path -LiteralPath $fullPath | Should -BeTrue
        $tb = New-PSTerminalUITestBackend -Width 100 -Height 30
        & $fullPath -Backend $tb -MaxFrames 2
        $tb.IsInitialized | Should -BeFalse
        $tb.CursorVisible | Should -BeTrue
        (Export-PSTerminalUIBufferText -Source $tb) | Should -Match ([regex]::Escape($Expect))
    }

    It 'Passes AST syntax validation cleanly across all example scripts' {
        $all = Get-ChildItem -LiteralPath $script:ExamplesDir -Recurse -Filter '*.ps1'
        $all.Count | Should -BeGreaterOrEqual 66
        foreach ($f in $all) {
            $errs = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$errs)
            @($errs | Where-Object { $_.ErrorId -ne 'TypeNotFound' }).Count | Should -Be 0
        }
    }
}
