#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTerminalUI.psd1') -Force
}

Describe 'Capabilities Detection' {
    It 'Detects TrueColor when COLORTERM=truecolor and interactive' {
        $caps = InModuleScope PSTerminalUI {
            Resolve-PSTerminalUITerminalCapability -EnvironmentOverride @{
                TERM      = 'xterm-256color'
                COLORTERM = 'truecolor'
            } -InteractiveOverride $true -InputRedirectedOverride $false -OutputRedirectedOverride $false
        }
        $caps.SupportsAnsiVt | Should -BeTrue
        $caps.HasTrueColor() | Should -BeTrue
        $caps.Has256Colors() | Should -BeTrue
        $caps.SupportsMouse | Should -BeTrue
    }

    It 'Disables color when NO_COLOR is set' {
        $caps = InModuleScope PSTerminalUI {
            Resolve-PSTerminalUITerminalCapability -EnvironmentOverride @{
                TERM      = 'xterm-256color'
                COLORTERM = 'truecolor'
                NO_COLOR  = '1'
            } -InteractiveOverride $true
        }
        $caps.HasColor() | Should -BeFalse
    }

    It 'Falls back to plain mode for TERM=dumb' {
        $caps = InModuleScope PSTerminalUI {
            Resolve-PSTerminalUITerminalCapability -EnvironmentOverride @{
                TERM = 'dumb'
            } -InteractiveOverride $true
        }
        $caps.SupportsAnsiVt | Should -BeFalse
        $caps.SupportsAlternateScreen | Should -BeFalse
    }

    It 'Caps Apple_Terminal to 256 colors instead of TrueColor' {
        $caps = InModuleScope PSTerminalUI {
            Resolve-PSTerminalUITerminalCapability -EnvironmentOverride @{
                TERM         = 'xterm-256color'
                TERM_PROGRAM = 'Apple_Terminal'
            } -InteractiveOverride $true
        }
        $caps.Has256Colors() | Should -BeTrue
        $caps.HasTrueColor() | Should -BeFalse
    }

    It 'Tests capabilities via public Test-PSTerminalUICapability cmdlet' {
        Test-PSTerminalUICapability -Capability TrueColor -Environment @{ TERM = 'xterm-256color'; COLORTERM = '24bit' } | Should -BeOfType [bool]
        $capsObj = Get-PSTerminalUICapability -Environment @{ TERM = 'xterm-256color'; COLORTERM = 'truecolor' }
        $capsObj.SupportsAnsiVt | Should -BeTrue
    }
}

Describe 'Geometry Primitives' {
    It 'Computes intersections, unions, and inner areas accurately' {
        $r1 = New-PSTerminalUIRect -X 2 -Y 2 -Width 10 -Height 6
        $r2 = New-PSTerminalUIRect -X 5 -Y 4 -Width 12 -Height 8
        $inter = $r1.Intersection($r2)
        $inter.X | Should -Be 5
        $inter.Y | Should -Be 4
        $inter.Width | Should -Be 7
        $inter.Height | Should -Be 4

        $union = $r1.Union($r2)
        $union.X | Should -Be 2
        $union.Y | Should -Be 2
        $union.Width | Should -Be 15
        $union.Height | Should -Be 10
    }

    It 'Clamps negative dimensions and collapses inner rects cleanly when padding exceeds size' {
        $rect = New-PSTerminalUIRect -X 0 -Y 0 -Width 4 -Height 3
        $margin = New-PSTerminalUIMargin -Horizontal 5 -Vertical 5
        $inner = $rect.Inner($margin)
        $inner.IsEmpty() | Should -BeTrue
        $inner.Width | Should -Be 0
        $inner.Height | Should -Be 0
    }

    It 'Checks boundary containment inclusively on left/top and exclusively on right/bottom' {
        $r = New-PSTerminalUIRect -X 10 -Y 5 -Width 4 -Height 3
        $r.Contains(10, 5) | Should -BeTrue
        $r.Contains(13, 7) | Should -BeTrue
        $r.Contains(14, 5) | Should -BeFalse
        $r.Contains(10, 8) | Should -BeFalse
    }
}

Describe 'Color, Style, and Theme' {
    It 'Parses 6-digit hex, 3-digit hex, rgb(), indexed, and named colors' {
        $c1 = New-PSTerminalUIColor -Hex '#FF8800'
        $c1.R | Should -Be 255
        $c1.G | Should -Be 136
        $c1.B | Should -Be 0

        $c2 = New-PSTerminalUIColor -Hex '#0F8'
        $c2.R | Should -Be 0
        $c2.G | Should -Be 255
        $c2.B | Should -Be 136

        $c3 = New-PSTerminalUIColor -Name 'rgb(10, 20, 30)'
        $c3.R | Should -Be 10
        $c3.G | Should -Be 20
        $c3.B | Should -Be 30

        $c4 = New-PSTerminalUIColor -Index 196
        $c4.Index | Should -Be 196

        $c5 = New-PSTerminalUIColor -Name 'LightCyan'
        $c5.Kind | Should -Be 'LightCyan'
    }

    It 'Rejects malformed hex strings cleanly' {
        { New-PSTerminalUIColor -Hex '#ZZZZZZ' } | Should -Throw
    }

    It 'Patches styles incrementally respecting AddModifier and SubModifier' {
        $base = New-PSTerminalUIStyle -Foreground Cyan -Background Black -Bold -Italic
        $patch = New-PSTerminalUIStyle -Foreground Yellow -Underlined -RemoveModifier Italic
        $merged = $base.Patch($patch)

        $merged.Fg.Kind | Should -Be 'Yellow'
        $merged.Bg.Kind | Should -Be 'Black'
        ([int]$merged.AddModifier -band [int][PsterminalUiModifier]::Bold) | Should -Not -Be 0
        ([int]$merged.AddModifier -band [int][PsterminalUiModifier]::Underlined) | Should -Not -Be 0
        ([int]$merged.AddModifier -band [int][PsterminalUiModifier]::Italic) | Should -Be 0
    }

    It 'Provides built-in themes and allows custom theme activation' {
        $dark = Get-PSTerminalUITheme -Name Dark
        $light = Get-PSTerminalUITheme -Name Light
        $hc = Get-PSTerminalUITheme -Name HighContrast

        $dark.Name | Should -Be 'Dark'
        $light.Name | Should -Be 'Light'
        $hc.Name | Should -Be 'HighContrast'

        $custom = New-PSTerminalUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{ Primary = (New-PSTerminalUIStyle -Foreground '#38BDF8' -Bold) }
        $previous = Get-PSTerminalUITheme
        try {
            $applied = Set-PSTerminalUITheme -Theme $custom
            $applied.Name | Should -Be 'Ocean'
            (Get-PSTerminalUITheme).Name | Should -Be 'Ocean'
        }
        finally {
            $null = Set-PSTerminalUITheme -Theme $previous
        }
    }
}
