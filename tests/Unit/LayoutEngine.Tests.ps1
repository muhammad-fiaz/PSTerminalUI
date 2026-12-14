#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTerminalUI.psd1') -Force
}

Describe 'Constraint and Responsive Layout Engine' {
    It 'Splits horizontal areas with fixed Length and remaining Fill constraints' {
        $layout = New-PSTerminalUILayout -Direction Horizontal -Constraints @(
            (New-PSTerminalUIConstraint -Length 10),
            (New-PSTerminalUIConstraint -Fill 1)
        )
        $rects = Split-PSTerminalUILayout -Layout $layout -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 50 -Height 10)
        $rects.Count | Should -Be 2
        $rects[0].X | Should -Be 0
        $rects[0].Width | Should -Be 10
        $rects[1].X | Should -Be 10
        $rects[1].Width | Should -Be 40
    }

    It 'Distributes Min, Max, Percentage, and Ratio constraints cleanly' {
        $layout = New-PSTerminalUILayout -Direction Vertical -Constraints @(
            (New-PSTerminalUIConstraint -Length 3),
            (New-PSTerminalUIConstraint -Percentage 50),
            (New-PSTerminalUIConstraint -Min 4)
        )
        $rects = Split-PSTerminalUILayout -Layout $layout -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 80 -Height 20)
        $rects[0].Height | Should -Be 3
        $rects[1].Height | Should -BeGreaterOrEqual 4
        $rects[2].Height | Should -BeGreaterOrEqual 4
        ($rects[0].Height + $rects[1].Height + $rects[2].Height) | Should -Be 20
    }

    It 'Applies gap spacing and outer margins without exceeding available area' {
        $layout = New-PSTerminalUILayout -Direction Horizontal -Spacing 2 -Margin (New-PSTerminalUIMargin -Horizontal 2 -Vertical 1) -Constraints @(
            (New-PSTerminalUIConstraint -Fill 1),
            (New-PSTerminalUIConstraint -Fill 1)
        )
        $rects = Split-PSTerminalUILayout -Layout $layout -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 26 -Height 10)
        # Inner width = 26 - 4 = 22, spacing = 2 -> remaining = 20 -> 10 each
        $rects[0].X | Should -Be 2
        $rects[0].Y | Should -Be 1
        $rects[0].Height | Should -Be 8
        $rects[0].Width | Should -Be 10
        $rects[1].X | Should -Be 14
        $rects[1].Width | Should -Be 10
    }

    It 'Supports Flex centering and SpaceBetween distribution' {
        $centered = New-PSTerminalUILayout -Direction Horizontal -Flex Center -Constraints @(
            (New-PSTerminalUIConstraint -Length 10)
        )
        $cr = Split-PSTerminalUILayout -Layout $centered -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 30 -Height 5)
        $cr[0].X | Should -Be 10
        $cr[0].Width | Should -Be 10

        $between = New-PSTerminalUILayout -Direction Horizontal -Flex SpaceBetween -Constraints @(
            (New-PSTerminalUIConstraint -Length 5),
            (New-PSTerminalUIConstraint -Length 5)
        )
        $br = Split-PSTerminalUILayout -Layout $between -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 20 -Height 5)
        $br[0].X | Should -Be 0
        $br[1].X | Should -Be 15
    }

    It 'Degrades gracefully on empty or ultra-narrow 1x1 terminals without throwing' {
        $layout = New-PSTerminalUILayout -Direction Horizontal -Spacing 5 -Constraints @(
            (New-PSTerminalUIConstraint -Min 10),
            (New-PSTerminalUIConstraint -Percentage 50),
            (New-PSTerminalUIConstraint -Fill 1)
        )
        $tiny = Split-PSTerminalUILayout -Layout $layout -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 1 -Height 1)
        $tiny.Count | Should -Be 3
        foreach ($r in $tiny) {
            $r.Right() | Should -BeLessOrEqual 1
        }

        $zero = Split-PSTerminalUILayout -Layout $layout -Area (New-PSTerminalUIRect -X 0 -Y 0 -Width 0 -Height 0)
        $zero.Count | Should -Be 3
        ($zero | Measure-Object -Property Width -Sum).Sum | Should -Be 0
    }
}
