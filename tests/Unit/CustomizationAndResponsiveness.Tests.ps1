#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'TUI Responsiveness Across Terminal Sizes and Live Resizing' {
    It 'Degrades gracefully across Wide, Medium, Narrow, and Ultra-Narrow (<Width>x<Height>) sizes' -ForEach @(
        @{ Width = 120; Height = 40 },
        @{ Width = 65; Height = 20 },
        @{ Width = 28; Height = 12 },
        @{ Width = 8; Height = 4 },
        @{ Width = 1; Height = 1 }
    ) {
        $backend = New-PSTUITestBackend -Width $Width -Height $Height
        $tbl = New-PSTUITable -Header @('Service', 'Status') -Rows @(@('api', 'OK'), @('worker', 'Warn')) -Widths @(
            (New-PSTUIConstraint -Fill 1),
            (New-PSTUIConstraint -Length 8)
        ) -Block (New-PSTUIBlock -Title 'Health')
        $gauge = New-PSTUIGauge -Percent 64 -UseUnicode -Label '64%'
        $chart = New-PSTUIChart -Datasets @(@{ Name = 'CPU'; Points = @(@(0, 10), @(100, 90)) })
        $dlg = New-PSTUIDialog -Title 'Alert' -Message 'Proceed?' -Buttons @('Yes', 'No')

        $app = New-PSTUIApplication -Backend $backend -MaxFrames 1 -View {
            param($frame)
            $rows = Split-PSTUILayout -Direction Vertical -Area $frame.Area -Constraints @(
                (New-PSTUIConstraint -Length 1),
                (New-PSTUIConstraint -Fill 1),
                (New-PSTUIConstraint -Fill 1)
            )
            $frame.RenderWidget($gauge, $rows[0])
            $frame.RenderWidget($tbl, $rows[1])
            $frame.RenderWidget($chart, $rows[2])
            if ($frame.Area.Width -ge 20 -and $frame.Area.Height -ge 8) {
                $frame.RenderWidget($dlg, $frame.Area)
            }
        }
        { Start-PSTUIApplication -Application $app } | Should -Not -Throw
        $lines = @(Export-PSTUIBufferText -Source $backend -AsLines)
        $lines.Count | Should -Be $Height
        foreach ($line in $lines) {
            (Get-PSTUIStringWidth -Text $line) | Should -BeLessOrEqual $Width
        }
    }

    It 'Handles multi-step shrink and expand resize sequences mid-loop' {
        $backend = New-PSTUITestBackend -Width 90 -Height 26
        $state = @{ Sizes = [System.Collections.Generic.List[string]]::new(); Phase = 0 }
        $app = New-PSTUIApplication -Backend $backend -TickRateMs 5 -MaxFrames 8 -State $state -Update {
            param($st, $ev, $ap)
            if ($ev -is [PstuiTickEvent]) {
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
            $pnl = New-PSTUIPanel -Title "Mode:$mode" -Child (New-PSTUITextWidget -Text "$($frame.Area.Width)x$($frame.Area.Height)")
            $frame.RenderWidget($pnl, $frame.Area)
        }
        Start-PSTUIApplication -Application $app
        $state.Sizes | Should -Contain '90x26'
        $state.Sizes | Should -Contain '45x14'
        $state.Sizes | Should -Contain '18x6'
        $state.Sizes | Should -Contain '100x30'
        (Export-PSTUIBufferText -Source $backend) | Should -Match 'Mode:Wide'
    }
}

Describe 'TUI Customization: Themes, Borders, Modifiers, Color Downgrading, and Custom Widgets' {
    It 'Applies custom registered themes and custom token keys cleanly across frames' {
        $custom = New-PSTUITheme -Name 'EmeraldLab' -BasePreset Dark -Tokens @{
            Primary     = (New-PSTUIStyle -Foreground '#10B981' -Bold)
            Border      = (New-PSTUIStyle -Foreground '#34D399')
            CustomBadge = (New-PSTUIStyle -Foreground '#064E3B' -Background '#6EE7B7' -Bold)
        } -Register

        $fetched = Get-PSTUITheme -Name 'EmeraldLab'
        $fetched.Name | Should -Be 'EmeraldLab'
        $fetched.Custom['CustomBadge'].Bg.G | Should -Be 231

        $backend = New-PSTUITestBackend -Width 40 -Height 6
        $app = New-PSTUIApplication -Backend $backend -MaxFrames 1 -Theme $custom -View {
            param($frame)
            $t = $frame.Theme
            $blk = New-PSTUIBlock -Title ' Custom Theme ' -BorderStyle $t.Border -TitleStyle $t.Primary -BorderType Thick
            $frame.RenderWidget($blk, $frame.Area)
            $inner = $blk.Inner($frame.Area)
            $frame.RenderWidget((New-PSTUIBadge -Text 'ACTIVE' -Style $t.Custom['CustomBadge']), $inner)
        }
        Start-PSTUIApplication -Application $app
        (Export-PSTUIBufferText -Source $backend) | Should -Match 'ACTIVE'
        $backend.Buffer.GetCell(0, 0).Fg.R | Should -Be 52
        $backend.Buffer.GetCell(0, 0).Fg.G | Should -Be 211
    }

    It 'Downsamples TrueColor accurately under Color256, Basic16, and NO_COLOR capabilities' {
        $rgbColor = New-PSTUIColor -Hex '#38BDF8'
        $sgr256 = $rgbColor.ResolveForDepth([PstuiColorDepth]::Ansi256).ToFgSgr()
        $sgr16 = $rgbColor.ResolveForDepth([PstuiColorDepth]::Ansi16).ToFgSgr()
        $sgrNone = $rgbColor.ResolveForDepth([PstuiColorDepth]::None).ToFgSgr()

        $sgr256 | Should -Match '^38;5;\d+$'
        $sgr16 | Should -Match '^(3[0-7]|9[0-7])$'
        $sgrNone | Should -Be '39'

        $capsNoColor = Get-PSTUICapability -Environment @{ TERM = 'xterm-256color'; NO_COLOR = '1' }
        $capsNoColor.ColorDepth | Should -Be ([PstuiColorDepth]::None)
    }

    It 'Supports custom ScriptMethod widgets alongside custom borders and HandleEvent hooks' {
        $customWidget = [PSCustomObject]@{ Label = 'CustomReady'; Activated = $false }
        $customWidget | Add-Member -MemberType ScriptMethod -Name Render -Value {
            param($area, $buffer)
            $st = if ($this.Activated) { New-PSTUIStyle -Foreground Green -Bold } else { New-PSTUIStyle -Foreground Yellow }
            $txt = "$($this.Label):$($this.Activated)"
            $null = $buffer.SetStringN($area.X, $area.Y, $txt, $area.Width, $st)
        }
        $customWidget | Add-Member -MemberType ScriptMethod -Name HandleEvent -Value {
            param($ev, $ctx)
            if ($ev -is [PstuiKeyEvent] -and $ev.Character -eq 'x') {
                $this.Activated = $true
                return $true
            }
            return $false
        }

        $backend = New-PSTUITestBackend -Width 30 -Height 4
        $backend.EnqueueEvent((New-PSTUIKeyEvent -Character 'x'))

        $app = New-PSTUIApplication -Backend $backend -TickRateMs 5 -MaxFrames 2 -Update {
            param($st, $ev, $ap)
            if ($ev -is [PstuiKeyEvent] -and $ev.Character -eq 'q') { return 'Quit' }
            $null = $customWidget.HandleEvent($ev, $st)
        } -View {
            param($frame)
            $frame.RenderWidget($customWidget, $frame.Area)
        }
        Start-PSTUIApplication -Application $app
        $customWidget.Activated | Should -BeTrue
        $cell = $backend.Buffer.GetCell(0, 0)
        $cell.Fg.Kind | Should -Be 'Green'
    }
}
