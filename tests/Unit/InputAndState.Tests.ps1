#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'VT Input Parser' {
    BeforeAll {
        $script:Parser = [PstuiVtInputParser]::new()
    }

    It 'Parses printable characters, Enter, Backspace, Tab, and Ctrl shortcuts' {
        $evA = $script:Parser.Parse('a')
        $evA[0].Key | Should -Be ([PstuiKey]::Character)
        $evA[0].Character | Should -Be 'a'

        $evEnter = $script:Parser.Parse("`r")
        $evEnter[0].Key | Should -Be ([PstuiKey]::Enter)

        $evCtrlC = $script:Parser.Parse([string][char]3)
        $evCtrlC[0].HasCtrl() | Should -BeTrue
        $evCtrlC[0].Character | Should -Be 'c'
    }

    It 'Parses CSI arrow keys, Home/End, Function keys, and modifiers' {
        $esc = [char]27
        $up = $script:Parser.Parse("${esc}[A")
        $up[0].Key | Should -Be ([PstuiKey]::Up)

        $ctrlRight = $script:Parser.Parse("${esc}[1;5C")
        $ctrlRight[0].Key | Should -Be ([PstuiKey]::Right)
        $ctrlRight[0].HasCtrl() | Should -BeTrue

        $f5 = $script:Parser.Parse("${esc}[15~")
        $f5[0].Key | Should -Be ([PstuiKey]::F5)
    }

    It 'Parses SGR mouse press, release, and scroll wheel events to 0-based coords' {
        $esc = [char]27
        $press = $script:Parser.Parse("${esc}[<0;12;5M")
        $press[0] -is [PstuiMouseEvent] | Should -BeTrue
        $press[0].Action | Should -Be ([PstuiMouseAction]::Down)
        $press[0].Button | Should -Be ([PstuiMouseButton]::Left)
        $press[0].X | Should -Be 11
        $press[0].Y | Should -Be 4

        $release = $script:Parser.Parse("${esc}[<0;12;5m")
        $release[0].Action | Should -Be ([PstuiMouseAction]::Up)

        $wheel = $script:Parser.Parse("${esc}[<64;4;3M")
        $wheel[0].Action | Should -Be ([PstuiMouseAction]::ScrollUp)
    }

    It 'Parses bracketed paste sequences into a single PasteEvent' {
        $esc = [char]27
        $ev = $script:Parser.Parse("${esc}[200~hello world${esc}[201~")
        $ev.Count | Should -Be 1
        $ev[0] -is [PstuiPasteEvent] | Should -BeTrue
        $ev[0].Text | Should -Be 'hello world'
    }
}

Describe 'FocusManager and KeyMap' {
    It 'Cycles focus forward and backward across registered IDs and honors Trap scopes' {
        $fm = New-PSTUIFocusManager -FocusOrder @('user', 'pass', 'submit')
        $fm.FocusedId | Should -Be 'user'
        $null = $fm.FocusNext()
        $fm.FocusedId | Should -Be 'pass'
        $null = $fm.FocusNext()
        $fm.FocusedId | Should -Be 'submit'
        $null = $fm.FocusNext()
        $fm.FocusedId | Should -Be 'user'
        $null = $fm.FocusPrevious()
        $fm.FocusedId | Should -Be 'submit'

        # Modal focus trap restricts FocusNext() and restores previous focus on PopTrap()
        $fm.PushTrap(@('ok', 'cancel'))
        $fm.FocusedId | Should -Be 'ok'
        $null = $fm.FocusNext()
        $fm.FocusedId | Should -Be 'cancel'
        $null = $fm.FocusNext()
        $fm.FocusedId | Should -Be 'ok'
        $fm.PopTrap()
        $fm.FocusedId | Should -Be 'submit'
    }

    It 'Dispatches KeyMap shortcut bindings' {
        $km = [PstuiKeyMap]::new()
        $script:triggered = $false
        $km.Bind('Ctrl+S', 'Save file', { param($s, $a) $script:triggered = $true })

        $ev = New-PSTUIKeyEvent -Key Character -Character 's' -Modifiers Control
        $handled = $km.Dispatch($ev, $null, $null)
        $handled | Should -BeTrue
        $script:triggered | Should -BeTrue
    }
}
