# Centralized ANSI / Virtual Terminal protocol encoder and differential batch formatter

class PstuiAnsiProtocol {
    static [string] MoveTo([int]$x, [int]$y) {
        $col = [Math]::Max(1, $x + 1)
        $row = [Math]::Max(1, $y + 1)
        return "`e[$row;${col}H"
    }

    static [string] HideCursor() { return "`e[?25l" }
    static [string] ShowCursor() { return "`e[?25h" }
    static [string] SaveCursor() { return "`e[s" }
    static [string] RestoreCursor() { return "`e[u" }
    static [string] EnterAltScreen() { return "`e[?1049h" }
    static [string] LeaveAltScreen() { return "`e[?1049l" }
    static [string] EnableMouse() { return "`e[?1000h`e[?1002h`e[?1006h" }
    static [string] DisableMouse() { return "`e[?1006l`e[?1002l`e[?1000l" }
    static [string] EnableBracketedPaste() { return "`e[?2004h" }
    static [string] DisableBracketedPaste() { return "`e[?2004l" }
    static [string] BeginSyncUpdate() { return "`e[?2026h" }
    static [string] EndSyncUpdate() { return "`e[?2026l" }
    static [string] ResetSgr() { return "`e[0m" }

    static [string] SetTitle([string]$title) {
        if ([string]::IsNullOrEmpty($title)) { return '' }
        # Strip C0/C1 control characters so user-provided titles cannot inject terminal escape sequences.
        $sb = [System.Text.StringBuilder]::new($title.Length)
        foreach ($rune in $title.EnumerateRunes()) {
            if (-not [System.Text.Rune]::IsControl($rune)) {
                $null = $sb.Append($rune.ToString())
            }
        }
        return "`e]0;$($sb.ToString())`a"
    }

    static [string] ClearRegion([PstuiClearType]$clearType) {
        switch ($clearType) {
            ([PstuiClearType]::All) { return "`e[2J" }
            ([PstuiClearType]::AfterCursor) { return "`e[J" }
            ([PstuiClearType]::BeforeCursor) { return "`e[1J" }
            ([PstuiClearType]::CurrentLine) { return "`e[2K" }
            ([PstuiClearType]::UntilNewLine) { return "`e[K" }
        }
        return "`e[2J"
    }

    static [void] AppendModifierDiff([System.Text.StringBuilder]$sb, [PstuiModifier]$from, [PstuiModifier]$to) {
        $removed = [int]$from -band (-bnot [int]$to)
        $added = [int]$to -band (-bnot [int]$from)

        if ($removed -ne 0) {
            if (($removed -band [int][PstuiModifier]::Bold) -ne 0 -or ($removed -band [int][PstuiModifier]::Dim) -ne 0) {
                $null = $sb.Append("`e[22m")
                # Re-enable remaining Bold/Dim if only one was removed
                if (([int]$to -band [int][PstuiModifier]::Bold) -ne 0) { $added = $added -bor [int][PstuiModifier]::Bold }
                if (([int]$to -band [int][PstuiModifier]::Dim) -ne 0) { $added = $added -bor [int][PstuiModifier]::Dim }
            }
            if (($removed -band [int][PstuiModifier]::Italic) -ne 0) { $null = $sb.Append("`e[23m") }
            $underlineMask = [int][PstuiModifier]::Underlined -bor [int][PstuiModifier]::DoubleUnderlined -bor
                [int][PstuiModifier]::UnderCurled -bor [int][PstuiModifier]::UnderDotted -bor [int][PstuiModifier]::UnderDashed
            if (($removed -band $underlineMask) -ne 0 -and ([int]$to -band $underlineMask) -eq 0) {
                $null = $sb.Append("`e[24m")
            }
            if (($removed -band [int][PstuiModifier]::SlowBlink) -ne 0 -or ($removed -band [int][PstuiModifier]::RapidBlink) -ne 0) {
                $null = $sb.Append("`e[25m")
            }
            if (($removed -band [int][PstuiModifier]::Reversed) -ne 0) { $null = $sb.Append("`e[27m") }
            if (($removed -band [int][PstuiModifier]::Hidden) -ne 0) { $null = $sb.Append("`e[28m") }
            if (($removed -band [int][PstuiModifier]::CrossedOut) -ne 0) { $null = $sb.Append("`e[29m") }
        }

        if ($added -ne 0) {
            if (($added -band [int][PstuiModifier]::Bold) -ne 0) { $null = $sb.Append("`e[1m") }
            if (($added -band [int][PstuiModifier]::Dim) -ne 0) { $null = $sb.Append("`e[2m") }
            if (($added -band [int][PstuiModifier]::Italic) -ne 0) { $null = $sb.Append("`e[3m") }
            if (($added -band [int][PstuiModifier]::Underlined) -ne 0) { $null = $sb.Append("`e[4m") }
            if (($added -band [int][PstuiModifier]::DoubleUnderlined) -ne 0) { $null = $sb.Append("`e[4:2m") }
            if (($added -band [int][PstuiModifier]::UnderCurled) -ne 0) { $null = $sb.Append("`e[4:3m") }
            if (($added -band [int][PstuiModifier]::UnderDotted) -ne 0) { $null = $sb.Append("`e[4:4m") }
            if (($added -band [int][PstuiModifier]::UnderDashed) -ne 0) { $null = $sb.Append("`e[4:5m") }
            if (($added -band [int][PstuiModifier]::SlowBlink) -ne 0) { $null = $sb.Append("`e[5m") }
            if (($added -band [int][PstuiModifier]::RapidBlink) -ne 0) { $null = $sb.Append("`e[6m") }
            if (($added -band [int][PstuiModifier]::Reversed) -ne 0) { $null = $sb.Append("`e[7m") }
            if (($added -band [int][PstuiModifier]::Hidden) -ne 0) { $null = $sb.Append("`e[8m") }
            if (($added -band [int][PstuiModifier]::CrossedOut) -ne 0) { $null = $sb.Append("`e[9m") }
        }
    }

    static [string] RenderDiffBatch(
        [System.Collections.Generic.List[PstuiDiffUpdate]]$updates,
        [PstuiTerminalCapabilities]$capabilities
    ) {
        if ($null -eq $updates -or $updates.Count -eq 0) { return '' }

        $colorDepth = if ($null -ne $capabilities) { $capabilities.ColorDepth } else { [PstuiColorDepth]::TrueColor }
        $useUnicode = if ($null -ne $capabilities) { $capabilities.SupportsUnicode } else { $true }
        $useSync = if ($null -ne $capabilities) { $capabilities.SupportsSynchronizedOutput } else { $false }

        $sb = [System.Text.StringBuilder]::new($updates.Count * 12 + 32)
        if ($useSync) {
            $null = $sb.Append([PstuiAnsiProtocol]::BeginSyncUpdate())
        }

        $activeFg = [PstuiColor]::Reset()
        $activeBg = [PstuiColor]::Reset()
        $activeUl = [PstuiColor]::Reset()
        $activeMod = [PstuiModifier]::None
        $hasLast = $false
        $lastX = 0
        $lastY = 0
        $lastW = 0

        foreach ($u in $updates) {
            $x = $u.X
            $y = $u.Y
            $cell = $u.Cell

            if (-not ($hasLast -and $y -eq $lastY -and ($lastX + $lastW) -eq $x)) {
                $null = $sb.Append([PstuiAnsiProtocol]::MoveTo($x, $y))
            }

            $cw = [Math]::Max(1, $cell.CellWidth())
            $uncertain = ($cw -gt 1) -and [PstuiUnicode]::HasUncertainWidth($cell.Symbol)
            if ($uncertain) {
                $hasLast = $false
            }
            else {
                $hasLast = $true
                $lastX = $x
                $lastY = $y
                $lastW = $cw
            }

            if ($colorDepth -ne [PstuiColorDepth]::None) {
                if ($cell.Modifier -ne $activeMod) {
                    [PstuiAnsiProtocol]::AppendModifierDiff($sb, $activeMod, $cell.Modifier)
                    $activeMod = $cell.Modifier
                }

                $targetFg = $cell.Fg.ResolveForDepth($colorDepth)
                $targetBg = $cell.Bg.ResolveForDepth($colorDepth)
                if (-not $targetFg.Equals($activeFg)) {
                    $null = $sb.Append("`e[").Append($targetFg.ToFgSgr()).Append('m')
                    $activeFg = $targetFg
                }
                if (-not $targetBg.Equals($activeBg)) {
                    $null = $sb.Append("`e[").Append($targetBg.ToBgSgr()).Append('m')
                    $activeBg = $targetBg
                }
                $targetUl = $cell.UnderlineColor.ResolveForDepth($colorDepth)
                if (-not $targetUl.Equals($activeUl)) {
                    $null = $sb.Append("`e[").Append($targetUl.ToUnderlineSgr()).Append('m')
                    $activeUl = $targetUl
                }
            }

            $sym = $cell.Symbol
            if (-not $useUnicode -and (-not [PstuiUnicode]::IsAsciiPrintable($sym))) {
                $sym = '?'
            }
            $null = $sb.Append($sym)
        }

        if ($colorDepth -ne [PstuiColorDepth]::None) {
            $null = $sb.Append("`e[0m")
        }
        if ($useSync) {
            $null = $sb.Append([PstuiAnsiProtocol]::EndSyncUpdate())
        }

        return $sb.ToString()
    }
}
