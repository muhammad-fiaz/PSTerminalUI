#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTerminalUI.psd1') -Force
}

Describe 'TUI Responsiveness Across Terminal Sizes and Live Resizing' {
    It 'Degrades gracefully across Wide, Medium, Narrow, and Ultra-Narrow (<Width>x<Height>) sizes' -ForEach @(
        @{ Width = 120; Height = 40 },
        @{ Width = 65; Height = 20 },
        @{ Width = 28; Height = 12 },
        @{ Width = 8; Height = 4 },
        @{ Width = 1; Height = 1 }
    ) {
        $backend = New-PSTerminalUITestBackend -Width $Width -Height $Height
        $tbl = New-PSTerminalUITable -Header @('Service', 'Status') -Rows @(@('api', 'OK'), @('worker', 'Warn')) -Widths @(
            (New-PSTerminalUIConstraint -Fill 1),
            (New-PSTerminalUIConstraint -Length 8)
        ) -Block (New-PSTerminalUIBlock -Title 'Health')
        $gauge = New-PSTerminalUIGauge -Percent 64 -UseUnicode -Label '64%'
        $chart = New-PSTerminalUIChart -Datasets @(@{ Name = 'CPU'; Points = @(@(0, 10), @(100, 90)) })
        $dlg = New-PSTerminalUIDialog -Title 'Alert' -Message 'Proceed?' -Buttons @('Yes', 'No')

        $app = New-PSTerminalUIApplication -Backend $backend -MaxFrames 1 -View {
            param($frame)
            $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
                (New-PSTerminalUIConstraint -Length 1),
                (New-PSTerminalUIConstraint -Fill 1),
                (New-PSTerminalUIConstraint -Fill 1)
            )
            $frame.RenderWidget($gauge, $rows[0])
            $frame.RenderWidget($tbl, $rows[1])
            $frame.RenderWidget($chart, $rows[2])
            if ($frame.Area.Width -ge 20 -and $frame.Area.Height -ge 8) {
                $frame.RenderWidget($dlg, $frame.Area)
            }
        }
        { Start-PSTerminalUIApplication -Application $app } | Should -Not -Throw
        $lines = @(Export-PSTerminalUIBufferText -Source $backend -AsLines)
        $lines.Count | Should -Be $Height
        foreach ($line in $lines) {
            (Get-PSTerminalUIStringWidth -Text $line) | Should -BeLessOrEqual $Width
        }
    }

    It 'Handles multi-step shrink and expand resize sequences mid-loop' {
        $backend = New-PSTerminalUITestBackend -Width 90 -Height 26
        $state = @{ Sizes = [System.Collections.Generic.List[string]]::new(); Phase = 0 }
        $app = New-PSTerminalUIApplication -Backend $backend -TickRateMs 5 -MaxFrames 8 -State $state -Update {
            param($st, $ev, $ap)
            if ($ev -is [PsterminalUiTickEvent]) {
                $st.Phase++
                switch ($st.Phase) {
                    1 { $ap.Backend.Resize(45, 14) }
                    2 { $ap.Backend.Resize(18, 6) }
                    3 { $ap.Backend.Resize(100, 30) }
                    default { return 'Quit' }
                }
            }
        } -View {
            param($frame, $st)
            $st.Sizes.Add("$($frame.Area.Width)x$($frame.Area.Height)")
            $mode = if ($frame.Area.Width -ge 80) { 'Wide' } elseif ($frame.Area.Width -ge 35) { 'Medium' } else { 'Compact' }
            $pnl = New-PSTerminalUIPanel -Title "Mode:$mode" -Child (New-PSTerminalUITextWidget -Text "$($frame.Area.Width)x$($frame.Area.Height)")
            $frame.RenderWidget($pnl, $frame.Area)
        }
        Start-PSTerminalUIApplication -Application $app
        $state.Sizes | Should -Contain '90x26'
        $state.Sizes | Should -Contain '45x14'
        $state.Sizes | Should -Contain '18x6'
        $state.Sizes | Should -Contain '100x30'
        (Export-PSTerminalUIBufferText -Source $backend) | Should -Match 'Mode:Wide'
    }
}

Describe 'TUI Customization: Themes, Borders, Modifiers, Color Downgrading, and Custom Widgets' {
    It 'Applies custom registered themes and custom token keys cleanly across frames' {
        $custom = New-PSTerminalUITheme -Name 'EmeraldLab' -BasePreset Dark -Tokens @{
            Primary     = (New-PSTerminalUIStyle -Foreground '#10B981' -Bold)
            Border      = (New-PSTerminalUIStyle -Foreground '#34D399')
            CustomBadge = (New-PSTerminalUIStyle -Foreground '#064E3B' -Background '#6EE7B7' -Bold)
        } -Register

        $fetched = Get-PSTerminalUITheme -Name 'EmeraldLab'
        $fetched.Name | Should -Be 'EmeraldLab'
        $fetched.Custom['CustomBadge'].Bg.G | Should -Be 231

        $backend = New-PSTerminalUITestBackend -Width 40 -Height 6
        $app = New-PSTerminalUIApplication -Backend $backend -MaxFrames 1 -Theme $custom -View {
            param($frame)
            $t = $frame.Theme
            $blk = New-PSTerminalUIBlock -Title ' Custom Theme ' -BorderStyle $t.Border -TitleStyle $t.Primary -BorderType Thick
            $frame.RenderWidget($blk, $frame.Area)
            $inner = $blk.Inner($frame.Area)
            $frame.RenderWidget((New-PSTerminalUIBadge -Text 'ACTIVE' -Style $t.Custom['CustomBadge']), $inner)
        }
        Start-PSTerminalUIApplication -Application $app
        (Export-PSTerminalUIBufferText -Source $backend) | Should -Match 'ACTIVE'
        $backend.Buffer.GetCell(0, 0).Fg.R | Should -Be 52
        $backend.Buffer.GetCell(0, 0).Fg.G | Should -Be 211
    }

    It 'Downsamples TrueColor accurately under Color256, Basic16, and NO_COLOR capabilities' {
        $rgbColor = New-PSTerminalUIColor -Hex '#38BDF8'
        $sgr256 = $rgbColor.ResolveForDepth([PsterminalUiColorDepth]::Ansi256).ToFgSgr()
        $sgr16 = $rgbColor.ResolveForDepth([PsterminalUiColorDepth]::Ansi16).ToFgSgr()
        $sgrNone = $rgbColor.ResolveForDepth([PsterminalUiColorDepth]::None).ToFgSgr()

        $sgr256 | Should -Match '^38;5;\d+$'
        $sgr16 | Should -Match '^(3[0-7]|9[0-7])$'
        $sgrNone | Should -Be '39'

        $capsNoColor = Get-PSTerminalUICapability -Environment @{ TERM = 'xterm-256color'; NO_COLOR = '1' }
        $capsNoColor.ColorDepth | Should -Be ([PsterminalUiColorDepth]::None)
    }

    It 'Supports custom ScriptMethod widgets alongside custom borders and HandleEvent hooks' {
        $customWidget = [PSCustomObject]@{ Label = 'CustomReady'; Activated = $false }
        $customWidget | Add-Member -MemberType ScriptMethod -Name Render -Value {
            param($area, $buffer)
            $st = if ($this.Activated) { New-PSTerminalUIStyle -Foreground Green -Bold } else { New-PSTerminalUIStyle -Foreground Yellow }
            $txt = "$($this.Label):$($this.Activated)"
            $null = $buffer.SetStringN($area.X, $area.Y, $txt, $area.Width, $st)
        }
        $customWidget | Add-Member -MemberType ScriptMethod -Name HandleEvent -Value {
            param($ev, $ctx)
            if ($ev -is [PsterminalUiKeyEvent] -and $ev.Character -eq 'x') {
                $this.Activated = $true
                return $true
            }
            return $false
        }

        $backend = New-PSTerminalUITestBackend -Width 30 -Height 4
        $backend.EnqueueEvent((New-PSTerminalUIKeyEvent -Character 'x'))

        $app = New-PSTerminalUIApplication -Backend $backend -TickRateMs 5 -MaxFrames 2 -Update {
            param($st, $ev, $ap)
            if ($ev -is [PsterminalUiKeyEvent] -and $ev.Character -eq 'q') { return 'Quit' }
            $null = $customWidget.HandleEvent($ev, $st)
        } -View {
            param($frame)
            $frame.RenderWidget($customWidget, $frame.Area)
        }
        Start-PSTerminalUIApplication -Application $app
        $customWidget.Activated | Should -BeTrue
        $cell = $backend.Buffer.GetCell(0, 0)
        $cell.Fg.Kind | Should -Be 'Green'
    }
}
