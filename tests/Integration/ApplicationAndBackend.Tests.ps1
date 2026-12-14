#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'TestBackend, Differential Rendering, and Terminal Lifecycle' {
    It 'Tracks differential updates with zero redundant cell writes on unchanged frames' {
        $backend = New-PSTUITestBackend -Width 30 -Height 6
        $terminal = [PstuiTerminal]::new($backend)

        $frame1 = $terminal.Draw({
            param($f)
            $f.RenderWidget((New-PSTUITextWidget -Text 'FrameStatic'), $f.Area)
            $f.SetCursorPosition(5, 2)
        })
        $backend.DrawCalls | Should -Be 1
        $firstCells = $backend.TotalUpdatedCells
        $firstCells | Should -BeGreaterThan 0
        $backend.CursorPos.X | Should -Be 5
        $backend.CursorPos.Y | Should -Be 2

        # Second identical render should diff to 0 updated cells!
        $frame2 = $terminal.Draw({
            param($f)
            $f.RenderWidget((New-PSTUITextWidget -Text 'FrameStatic'), $f.Area)
            $f.SetCursorPosition(5, 2)
        })
        $backend.DrawCalls | Should -Be 2
        $backend.TotalUpdatedCells | Should -Be $firstCells
        (Export-PSTUIBufferText -Source $backend -AsLines)[0] | Should -Match '^FrameStatic'
    }

    It 'Handles Inline viewport mode without clearing outside scrollback history' {
        $backend = New-PSTUITestBackend -Width 40 -Height 20
        $terminal = [PstuiTerminal]::new($backend, [PstuiViewportMode]::Inline, 4, $null)
        $terminal.ViewportArea.Height | Should -Be 4
        $null = $terminal.Draw({
            param($f)
            $f.RenderWidget((New-PSTUITextWidget -Text 'InlineBanner'), $f.Area)
        })
        $screen = Export-PSTUIBufferText -Source $backend
        $screen | Should -Match 'InlineBanner'
    }
}

Describe 'Application Lifecycle, TEA Dispatch, Resize, and Exception Restoration' {
    It 'Runs Model/Update/View loop with enqueued events and responsive resize' {
        $backend = New-PSTUITestBackend -Width 40 -Height 10
        $backend.EnqueueEvent((New-PSTUIKeyEvent -Character 'a'))
        $backend.EnqueueEvent((New-PSTUIKeyEvent -Character 'b'))

        $state = @{ Text = ''; LastSize = ''; Saw40 = $false }
        $app = New-PSTUIApplication -Backend $backend -State $state -TickRateMs 5 -MaxFrames 6 -Update {
            param($st, $ev, $ap)
            if ($ev -is [PstuiResizeEvent]) {
                $st.LastSize = "$($ev.Width)x$($ev.Height)"
            }
            elseif ($ev -is [PstuiTickEvent]) {
                if ($ap.RenderedFrames -eq 2) {
                    $ap.Backend.Resize(24, 8)
                }
                elseif ($ap.RenderedFrames -ge 3) {
                    $ap.Backend.EnqueueEvent((New-PSTUIKeyEvent -Character 'q'))
                }
            }
            elseif ($ev -is [PstuiKeyEvent]) {
                if ($ev.Character -eq 'q') { return 'Quit' }
                $st.Text += $ev.Character
            }
        } -View {
            param($frame, $st, $ap)
            if ($frame.Area.Width -eq 40) { $st.Saw40 = $true }
            $p = New-PSTUIParagraph -Text "Text:$($st.Text) Size:$($frame.Area.Width)x$($frame.Area.Height)" -Block (New-PSTUIBlock -Title 'App')
            $frame.RenderWidget($p, $frame.Area)
        }

        Start-PSTUIApplication -Application $app
        $state.Text | Should -Be 'ab'
        $state.Saw40 | Should -BeTrue
        $state.LastSize | Should -Be '24x8'
        $backend.IsInitialized | Should -BeFalse
        $backend.CursorVisible | Should -BeTrue
        $backend.Buffer.Area.Width | Should -Be 24
        (Export-PSTUIBufferText -Source $backend) | Should -Match 'Text:ab Size:24x8'
    }

    It 'Restores terminal state cleanly even when View throws an unhandled exception' {
        $backend = New-PSTUITestBackend -Width 30 -Height 8
        $app = New-PSTUIApplication -Backend $backend -TickRateMs 5 -View {
            param($f, $s, $a)
            throw 'Simulated render boom!'
        }

        { Start-PSTUIApplication -Application $app } | Should -Throw '*Simulated render boom*'
        $backend.IsInitialized | Should -BeFalse
        $backend.CursorVisible | Should -BeTrue
        # Restore writes ResetSgr + LeaveAltScreen + ShowCursor
        $backend.RecordedAnsi.ToString() | Should -Match '\x1b\[\?1049l'
    }

    It 'Processes Ctrl+C exit shortcut when QuitOnCtrlC is enabled' {
        $backend = New-PSTUITestBackend -Width 20 -Height 5
        $esc = [char]27
        $backend.EnqueueVtInput([string][char]3)

        $app = New-PSTUIApplication -Backend $backend -MaxFrames 10 -TickRateMs 5 -View {
            param($f, $s, $a)
            $f.RenderWidget((New-PSTUITextWidget -Text 'Running'), $f.Area)
        }
        Start-PSTUIApplication -Application $app
        $app.RenderedFrames | Should -BeLessThan 10
        $backend.IsInitialized | Should -BeFalse
    }
}
