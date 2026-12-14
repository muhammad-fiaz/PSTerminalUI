#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'PSTerminalUI.psd1') -Force
}

Describe 'Unicode Width and ANSI Conversion' {
    It 'Computes display width accurately for ASCII, CJK double-width, and combining diacritics' {
        Get-PSTerminalUIStringWidth -Text 'Hello' | Should -Be 5
        Get-PSTerminalUIStringWidth -Text '日本語' | Should -Be 6
        # Combining acute accent over 'e' remains width 1
        $combined = "e`u{0301}"
        Get-PSTerminalUIStringWidth -Text $combined | Should -Be 1
        # Wide heart + VS16 presentation selector is treated as wide
        Get-PSTerminalUIStringWidth -Text "`u{2764}`u{FE0F}" | Should -Be 2
        [PsterminalUiUnicode]::HasUncertainWidth("`u{2764}`u{FE0F}") | Should -BeTrue
    }

    It 'Converts SGR ANSI strings into styled PsterminalUiText lines' {
        $esc = [char]27
        $ansi = "${esc}[1;36mOK${esc}[0m status ${esc}[31mERR${esc}[0m"
        $txt = ConvertFrom-PSTerminalUIAnsi -Text $ansi
        $txt.Height() | Should -Be 1
        $txt.Lines[0].Spans.Count | Should -BeGreaterOrEqual 3
        $txt.Lines[0].Spans[0].Content | Should -Be 'OK'
        $txt.Lines[0].Spans[0].Style.Fg.Kind | Should -Be 'Cyan'
        $txt.Lines[0].Spans[2].Content | Should -Be 'ERR'
        $txt.Lines[0].Spans[2].Style.Fg.Kind | Should -Be 'Red'
    }
}

Describe 'Buffer Cell Operations and Diff Engine' {
    It 'Clips strings to buffer boundaries without overflowing row length' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 6 2)
        $buf.SetString(2, 0, 'ABCDEFG', (New-PSTerminalUIStyle))
        $lines = $buf.ExportLines()
        $lines[0] | Should -Be '  ABCD'
        $lines[1] | Should -Be '      '
    }

    It 'Drops double-width CJK glyphs that would exceed remaining width and resets trailing cell' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 3 1)
        # Column 2 has only 1 cell left; width-2 CJK char must not partially overflow
        $end = $buf.SetStringN(0, 0, 'A日B', 3, (New-PSTerminalUIStyle))
        $buf.GetCell(0, 0).Symbol | Should -Be 'A'
        $buf.GetCell(1, 0).Symbol | Should -Be '日'
        $buf.GetCell(1, 0).CellWidth() | Should -Be 2
        $buf.GetCell(2, 0).Symbol | Should -Be ' '
        $end.X | Should -Be 3

        $narrowEnd = $buf.SetStringN(2, 0, '日', 1, (New-PSTerminalUIStyle))
        $narrowEnd.X | Should -Be 2
    }

    It 'Produces zero diff updates for identical buffers and minimal diff updates on single-cell change' {
        $b1 = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 10 3)
        $b2 = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 10 3)
        $style = New-PSTerminalUIStyle -Foreground Green
        $b1.SetString(0, 0, 'Hello', $style)
        $b2.SetString(0, 0, 'Hello', $style)

        $emptyDiff = $b1.Diff($b2)
        $emptyDiff.Count | Should -Be 0

        $b2.SetString(1, 0, 'a', $style)
        $diff = $b1.Diff($b2)
        $diff.Count | Should -Be 1
        $diff[0].X | Should -Be 1
        $diff[0].Y | Should -Be 0
        $diff[0].Cell.Symbol | Should -Be 'a'

        # Regression: case-only change ('A' -> 'a') must emit a diff update!
        $casePrev = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 4 1)
        $caseNext = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 4 1)
        $casePrev.SetString(0, 0, 'A', $style)
        $caseNext.SetString(0, 0, 'a', $style)
        $caseDiff = $casePrev.Diff($caseNext)
        $caseDiff.Count | Should -Be 1
        $caseDiff[0].Cell.Symbol | Should -ceq 'a'
    }

    It 'Emits trailing-cell updates when narrow glyph with background overwrites a wide glyph' {
        $prev = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 4 1)
        $next = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 4 1)
        $bgStyle = New-PSTerminalUIStyle -Background Blue
        $prev.SetString(0, 0, '日', $bgStyle)
        $next.SetString(0, 0, 'X', (New-PSTerminalUIStyle))

        $diff = $prev.Diff($next)
        # Replacing '日' (width 2, styled bg) with 'X' (width 1) must update col 0 and clear col 1
        $xs = @($diff | ForEach-Object { $_.X })
        $xs | Should -Contain 0
        $xs | Should -Contain 1
    }

    It 'Resizes buffer safely without throwing on 0x0 or expansion' {
        $buf = New-PSTerminalUIBuffer -Area (New-PSTerminalUIRect 0 0 5 2)
        $buf.SetString(0, 0, 'Hi', (New-PSTerminalUIStyle))
        $buf.Resize((New-PSTerminalUIRect -X 0 -Y 0 -Width 8 -Height 4))
        $buf.Area.Width | Should -Be 8
        $buf.Area.Height | Should -Be 4

        $buf.Resize((New-PSTerminalUIRect -X 0 -Y 0 -Width 0 -Height 0))
        $buf.Area.IsEmpty() | Should -BeTrue
        $buf.ExportLines().Count | Should -Be 0
    }
}
