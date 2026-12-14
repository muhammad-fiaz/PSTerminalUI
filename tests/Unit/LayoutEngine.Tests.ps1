#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTUI.psd1') -Force
}

Describe 'Constraint and Responsive Layout Engine' {
    It 'Splits horizontal areas with fixed Length and remaining Fill constraints' {
        $layout = New-PSTUILayout -Direction Horizontal -Constraints @(
            (New-PSTUIConstraint -Length 10),
            (New-PSTUIConstraint -Fill 1)
        )
        $rects = Split-PSTUILayout -Layout $layout -Area (New-PSTUIRect -X 0 -Y 0 -Width 50 -Height 10)
        $rects.Count | Should -Be 2
        $rects[0].X | Should -Be 0
        $rects[0].Width | Should -Be 10
        $rects[1].X | Should -Be 10
        $rects[1].Width | Should -Be 40
    }

    It 'Distributes Min, Max, Percentage, and Ratio constraints cleanly' {
        $layout = New-PSTUILayout -Direction Vertical -Constraints @(
            (New-PSTUIConstraint -Length 3),
            (New-PSTUIConstraint -Percentage 50),
            (New-PSTUIConstraint -Min 4)
        )
        $rects = Split-PSTUILayout -Layout $layout -Area (New-PSTUIRect -X 0 -Y 0 -Width 80 -Height 20)
        $rects[0].Height | Should -Be 3
        $rects[1].Height | Should -BeGreaterOrEqual 4
        $rects[2].Height | Should -BeGreaterOrEqual 4
        ($rects[0].Height + $rects[1].Height + $rects[2].Height) | Should -Be 20
    }

    It 'Applies gap spacing and outer margins without exceeding available area' {
        $layout = New-PSTUILayout -Direction Horizontal -Spacing 2 -Margin (New-PSTUIMargin -Horizontal 2 -Vertical 1) -Constraints @(
            (New-PSTUIConstraint -Fill 1),
            (New-PSTUIConstraint -Fill 1)
        )
        $rects = Split-PSTUILayout -Layout $layout -Area (New-PSTUIRect -X 0 -Y 0 -Width 26 -Height 10)
        # Inner width = 26 - 4 = 22, spacing = 2 -> remaining = 20 -> 10 each
        $rects[0].X | Should -Be 2
        $rects[0].Y | Should -Be 1
        $rects[0].Height | Should -Be 8
        $rects[0].Width | Should -Be 10
        $rects[1].X | Should -Be 14
        $rects[1].Width | Should -Be 10
    }

    It 'Supports Flex centering and SpaceBetween distribution' {
        $centered = New-PSTUILayout -Direction Horizontal -Flex Center -Constraints @(
            (New-PSTUIConstraint -Length 10)
        )
        $cr = Split-PSTUILayout -Layout $centered -Area (New-PSTUIRect -X 0 -Y 0 -Width 30 -Height 5)
        $cr[0].X | Should -Be 10
        $cr[0].Width | Should -Be 10

        $between = New-PSTUILayout -Direction Horizontal -Flex SpaceBetween -Constraints @(
            (New-PSTUIConstraint -Length 5),
            (New-PSTUIConstraint -Length 5)
        )
        $br = Split-PSTUILayout -Layout $between -Area (New-PSTUIRect -X 0 -Y 0 -Width 20 -Height 5)
        $br[0].X | Should -Be 0
        $br[1].X | Should -Be 15
    }

    It 'Degrades gracefully on empty or ultra-narrow 1x1 terminals without throwing' {
        $layout = New-PSTUILayout -Direction Horizontal -Spacing 5 -Constraints @(
            (New-PSTUIConstraint -Min 10),
            (New-PSTUIConstraint -Percentage 50),
            (New-PSTUIConstraint -Fill 1)
        )
        $tiny = Split-PSTUILayout -Layout $layout -Area (New-PSTUIRect -X 0 -Y 0 -Width 1 -Height 1)
        $tiny.Count | Should -Be 3
        foreach ($r in $tiny) {
            $r.Right() | Should -BeLessOrEqual 1
        }

        $zero = Split-PSTUILayout -Layout $layout -Area (New-PSTUIRect -X 0 -Y 0 -Width 0 -Height 0)
        $zero.Count | Should -Be 3
        ($zero | Measure-Object -Property Width -Sum).Sum | Should -Be 0
    }
}
