# Border symbol sets, box-drawing merge strategies, bar/scrollbar glyphs, spinners, and Braille bitmasks

class PsterminalUiBorderSet {
    [string]$TopLeft
    [string]$TopRight
    [string]$BottomLeft
    [string]$BottomRight
    [string]$VerticalLeft
    [string]$VerticalRight
    [string]$HorizontalTop
    [string]$HorizontalBottom

    PsterminalUiBorderSet(
        [string]$tl, [string]$tr, [string]$bl, [string]$br,
        [string]$vl, [string]$vr, [string]$ht, [string]$hb
    ) {
        $this.TopLeft = $tl
        $this.TopRight = $tr
        $this.BottomLeft = $bl
        $this.BottomRight = $br
        $this.VerticalLeft = $vl
        $this.VerticalRight = $vr
        $this.HorizontalTop = $ht
        $this.HorizontalBottom = $hb
    }
}

class PsterminalUiSymbols {
    static [PsterminalUiBorderSet] GetBorderSet([PsterminalUiBorderType]$borderType, [bool]$unicode) {
        if (-not $unicode -or $borderType -eq [PsterminalUiBorderType]::Ascii) {
            return [PsterminalUiBorderSet]::new('+', '+', '+', '+', '|', '|', '-', '-')
        }
        switch ($borderType) {
            ([PsterminalUiBorderType]::Plain) { return [PsterminalUiBorderSet]::new('┌', '┐', '└', '┘', '│', '│', '─', '─') }
            ([PsterminalUiBorderType]::Rounded) { return [PsterminalUiBorderSet]::new('╭', '╮', '╰', '╯', '│', '│', '─', '─') }
            ([PsterminalUiBorderType]::Double) { return [PsterminalUiBorderSet]::new('╔', '╗', '╚', '╝', '║', '║', '═', '═') }
            ([PsterminalUiBorderType]::Thick) { return [PsterminalUiBorderSet]::new('┏', '┓', '┗', '┛', '┃', '┃', '━', '━') }
            ([PsterminalUiBorderType]::LightDoubleDashed) { return [PsterminalUiBorderSet]::new('┌', '┐', '└', '┘', '╎', '╎', '╌', '╌') }
            ([PsterminalUiBorderType]::HeavyDoubleDashed) { return [PsterminalUiBorderSet]::new('┏', '┓', '┗', '┛', '╏', '╏', '╍', '╍') }
            ([PsterminalUiBorderType]::LightTripleDashed) { return [PsterminalUiBorderSet]::new('┌', '┐', '└', '┘', '┆', '┆', '┄', '┄') }
            ([PsterminalUiBorderType]::HeavyTripleDashed) { return [PsterminalUiBorderSet]::new('┏', '┓', '┗', '┛', '┇', '┇', '┅', '┅') }
            ([PsterminalUiBorderType]::QuadrantInside) { return [PsterminalUiBorderSet]::new('▗', '▖', '▝', '▘', '▐', '▌', '▄', '▀') }
            ([PsterminalUiBorderType]::QuadrantOutside) { return [PsterminalUiBorderSet]::new('▛', '▜', '▙', '▟', '▌', '▐', '▀', '▄') }
            default { return [PsterminalUiBorderSet]::new('┌', '┐', '└', '┘', '│', '│', '─', '─') }
        }
        return [PsterminalUiBorderSet]::new('┌', '┐', '└', '┘', '│', '│', '─', '─')
    }

    # Box-drawing arm descriptor: Up, Right, Down, Left (0=None, 1=Light, 2=Heavy, 3=Double)
    hidden static [hashtable]$BoxArms = @{
        '─' = @(0, 1, 0, 1); '━' = @(0, 2, 0, 2); '═' = @(0, 3, 0, 3)
        '│' = @(1, 0, 1, 0); '┃' = @(2, 0, 2, 0); '║' = @(3, 0, 3, 0)
        '┌' = @(0, 1, 1, 0); '┍' = @(0, 2, 1, 0); '┎' = @(0, 1, 2, 0); '┏' = @(0, 2, 2, 0)
        '┐' = @(0, 0, 1, 1); '┑' = @(0, 0, 1, 2); '┒' = @(0, 0, 2, 1); '┓' = @(0, 0, 2, 2)
        '└' = @(1, 1, 0, 0); '┕' = @(1, 2, 0, 0); '┖' = @(2, 1, 0, 0); '┗' = @(2, 2, 0, 0)
        '┘' = @(1, 0, 0, 1); '┙' = @(1, 0, 0, 2); '┚' = @(2, 0, 0, 1); '┛' = @(2, 0, 0, 2)
        '├' = @(1, 1, 1, 0); '┝' = @(1, 2, 1, 0); '┞' = @(2, 1, 1, 0); '┟' = @(1, 1, 2, 0)
        '┠' = @(2, 1, 2, 0); '┡' = @(2, 2, 1, 0); '┢' = @(1, 2, 2, 0); '┣' = @(2, 2, 2, 0)
        '┤' = @(1, 0, 1, 1); '┥' = @(1, 0, 1, 2); '┦' = @(2, 0, 1, 1); '┧' = @(1, 0, 2, 1)
        '┨' = @(2, 0, 2, 1); '┩' = @(2, 0, 1, 2); '┪' = @(1, 0, 2, 2); '┫' = @(2, 0, 2, 2)
        '┬' = @(0, 1, 1, 1); '┭' = @(0, 1, 1, 2); '┮' = @(0, 2, 1, 1); '┯' = @(0, 2, 1, 2)
        '┰' = @(0, 1, 2, 1); '┱' = @(0, 1, 2, 2); '┲' = @(0, 2, 2, 1); '┳' = @(0, 2, 2, 2)
        '┴' = @(1, 1, 0, 1); '┵' = @(1, 1, 0, 2); '┶' = @(1, 2, 0, 1); '┷' = @(1, 2, 0, 2)
        '┸' = @(2, 1, 0, 1); '┹' = @(2, 1, 0, 2); '┺' = @(2, 2, 0, 1); '┻' = @(2, 2, 0, 2)
        '┼' = @(1, 1, 1, 1); '┽' = @(1, 1, 1, 2); '┾' = @(1, 2, 1, 1); '┿' = @(1, 2, 1, 2)
        '╀' = @(2, 1, 1, 1); '╁' = @(1, 1, 2, 1); '╂' = @(2, 1, 2, 1); '╃' = @(2, 1, 1, 2)
        '╄' = @(2, 2, 1, 1); '╅' = @(1, 1, 2, 2); '╆' = @(1, 2, 2, 1); '╇' = @(2, 2, 1, 2)
        '╈' = @(1, 2, 2, 2); '╉' = @(2, 1, 2, 2); '╊' = @(2, 2, 2, 1); '╋' = @(2, 2, 2, 2)
        '╔' = @(0, 3, 3, 0); '╗' = @(0, 0, 3, 3); '╚' = @(3, 3, 0, 0); '╝' = @(3, 0, 0, 3)
        '╠' = @(3, 3, 3, 0); '╣' = @(3, 0, 3, 3); '╦' = @(0, 3, 3, 3); '╩' = @(3, 3, 0, 3)
        '╬' = @(3, 3, 3, 3)
        '╒' = @(0, 3, 1, 0); '╓' = @(0, 1, 3, 0); '╕' = @(0, 0, 1, 3); '╖' = @(0, 0, 3, 1)
        '╘' = @(1, 3, 0, 0); '╙' = @(3, 1, 0, 0); '╛' = @(1, 0, 0, 3); '╜' = @(3, 0, 0, 1)
        '╞' = @(1, 3, 1, 0); '╟' = @(3, 1, 3, 0); '╡' = @(1, 0, 1, 3); '╢' = @(3, 0, 3, 1)
        '╤' = @(0, 3, 1, 3); '╥' = @(0, 1, 3, 1); '╧' = @(1, 3, 0, 3); '╨' = @(3, 1, 0, 1)
        '╪' = @(1, 3, 1, 3); '╫' = @(3, 1, 3, 1)
    }
    hidden static [hashtable]$ReverseBoxArms = $null

    hidden static [void] EnsureReverseBoxMap() {
        if ($null -ne [PsterminalUiSymbols]::ReverseBoxArms) { return }
        $rev = @{}
        foreach ($kvp in [PsterminalUiSymbols]::BoxArms.GetEnumerator()) {
            $key = ($kvp.Value -join ',')
            $rev[$key] = $kvp.Key
        }
        [PsterminalUiSymbols]::ReverseBoxArms = $rev
    }

    static [string] MergeBoxSymbol([string]$prev, [string]$next, [PsterminalUiMergeStrategy]$strategy) {
        if ($strategy -eq [PsterminalUiMergeStrategy]::Replace -or [string]::IsNullOrEmpty($prev) -or $prev -eq ' ') {
            return $next
        }
        [PsterminalUiSymbols]::EnsureReverseBoxMap()

        $normalize = {
            param([string]$s, [bool]$fuzzy)
            if (-not $fuzzy) { return $s }
            switch ($s) {
                '╭' { return '┌' }
                '╮' { return '┐' }
                '╰' { return '└' }
                '╯' { return '┘' }
                '╌' { return '─' }
                '┄' { return '─' }
                '┈' { return '─' }
                '╍' { return '━' }
                '┅' { return '━' }
                '┉' { return '━' }
                '╎' { return '│' }
                '┆' { return '│' }
                '┊' { return '│' }
                '╏' { return '┃' }
                '┇' { return '┃' }
                '┋' { return '┃' }
                default { return $s }
            }
        }

        $isFuzzy = ($strategy -eq [PsterminalUiMergeStrategy]::Fuzzy)
        $pNorm = & $normalize $prev $isFuzzy
        $nNorm = & $normalize $next $isFuzzy

        if (-not [PsterminalUiSymbols]::BoxArms.ContainsKey($pNorm) -or -not [PsterminalUiSymbols]::BoxArms.ContainsKey($nNorm)) {
            return $next
        }

        $a1 = [PsterminalUiSymbols]::BoxArms[$pNorm]
        $a2 = [PsterminalUiSymbols]::BoxArms[$nNorm]
        $merged = @(0, 0, 0, 0)
        for ($i = 0; $i -lt 4; $i++) {
            if ($a2[$i] -ne 0) { $merged[$i] = $a2[$i] }
            else { $merged[$i] = $a1[$i] }
        }
        $key = ($merged -join ',')
        if ([PsterminalUiSymbols]::ReverseBoxArms.ContainsKey($key)) {
            return [PsterminalUiSymbols]::ReverseBoxArms[$key]
        }

        if ($isFuzzy) {
            # Harmonize double vs heavy toward the incoming symbol's style.
            $preferDouble = ($a2 -contains 3)
            for ($i = 0; $i -lt 4; $i++) {
                if ($preferDouble -and $merged[$i] -eq 2) { $merged[$i] = 3 }
                elseif ((-not $preferDouble) -and $merged[$i] -eq 3) { $merged[$i] = 2 }
            }
            $key2 = ($merged -join ',')
            if ([PsterminalUiSymbols]::ReverseBoxArms.ContainsKey($key2)) {
                return [PsterminalUiSymbols]::ReverseBoxArms[$key2]
            }
            # Fallback to plain light lines if still unmapped
            for ($i = 0; $i -lt 4; $i++) {
                if ($merged[$i] -gt 0) { $merged[$i] = 1 }
            }
            $key3 = ($merged -join ',')
            if ([PsterminalUiSymbols]::ReverseBoxArms.ContainsKey($key3)) {
                return [PsterminalUiSymbols]::ReverseBoxArms[$key3]
            }
        }

        return $next
    }

    static [string[]] GetBarLevels([bool]$unicode) {
        if (-not $unicode) {
            return @(' ', '.', ':', '-', '=', '+', '*', '#', '#')
        }
        return @(' ', '▁', '▂', '▃', '▄', '▅', '▆', '▇', '█')
    }

    static [string[]] GetHorizontalBlockFractions([bool]$unicode) {
        if (-not $unicode) {
            return @(' ', '.', ':', '-', '=', '+', '*', '#', '#')
        }
        return @(' ', '▏', '▎', '▍', '▌', '▋', '▊', '▉', '█')
    }

    static [string[]] GetSpinnerFrames([PsterminalUiSpinnerStyle]$style, [bool]$unicode) {
        if (-not $unicode -or $style -eq [PsterminalUiSpinnerStyle]::Ascii) {
            return @('|', '/', '-', '\')
        }
        switch ($style) {
            ([PsterminalUiSpinnerStyle]::Dots) { return @('⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏') }
            ([PsterminalUiSpinnerStyle]::Line) { return @('─', '\', '|', '/') }
            ([PsterminalUiSpinnerStyle]::Arc) { return @('◜', '◠', '◝', '◞', '◡', '◟') }
            ([PsterminalUiSpinnerStyle]::Box) { return @('▖', '▘', '▝', '▗') }
            ([PsterminalUiSpinnerStyle]::Arrow) { return @('←', '↖', '↑', '↗', '→', '↘', '↓', '↙') }
            ([PsterminalUiSpinnerStyle]::Bounce) { return @('⠁', '⠂', '⠄', '⡀', '⢀', '⠠', '⠐', '⠈') }
            default { return @('⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏') }
        }
        return @('|', '/', '-', '\')
    }

    # Braille 2x4 subpixel bitmask table (row 0..3, col 0..1)
    hidden static [int[,]]$BrailleBits = [int[,]]::new(4, 2)
    static PsterminalUiSymbols() {
        [PsterminalUiSymbols]::BrailleBits[0, 0] = 0x01
        [PsterminalUiSymbols]::BrailleBits[1, 0] = 0x02
        [PsterminalUiSymbols]::BrailleBits[2, 0] = 0x04
        [PsterminalUiSymbols]::BrailleBits[3, 0] = 0x40
        [PsterminalUiSymbols]::BrailleBits[0, 1] = 0x08
        [PsterminalUiSymbols]::BrailleBits[1, 1] = 0x10
        [PsterminalUiSymbols]::BrailleBits[2, 1] = 0x20
        [PsterminalUiSymbols]::BrailleBits[3, 1] = 0x80
    }
}
