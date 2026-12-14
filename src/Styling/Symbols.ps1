# Border symbol sets, box-drawing merge strategies, bar/scrollbar glyphs, spinners, and Braille bitmasks

class PstuiBorderSet {
    [string]$TopLeft
    [string]$TopRight
    [string]$BottomLeft
    [string]$BottomRight
    [string]$VerticalLeft
    [string]$VerticalRight
    [string]$HorizontalTop
    [string]$HorizontalBottom

    PstuiBorderSet(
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

class PstuiSymbols {
    static [PstuiBorderSet] GetBorderSet([PstuiBorderType]$borderType, [bool]$unicode) {
        if (-not $unicode -or $borderType -eq [PstuiBorderType]::Ascii) {
            return [PstuiBorderSet]::new('+', '+', '+', '+', '|', '|', '-', '-')
        }
        switch ($borderType) {
            ([PstuiBorderType]::Plain) { return [PstuiBorderSet]::new('┌', '┐', '└', '┘', '│', '│', '─', '─') }
            ([PstuiBorderType]::Rounded) { return [PstuiBorderSet]::new('╭', '╮', '╰', '╯', '│', '│', '─', '─') }
            ([PstuiBorderType]::Double) { return [PstuiBorderSet]::new('╔', '╗', '╚', '╝', '║', '║', '═', '═') }
            ([PstuiBorderType]::Thick) { return [PstuiBorderSet]::new('┏', '┓', '┗', '┛', '┃', '┃', '━', '━') }
            ([PstuiBorderType]::LightDoubleDashed) { return [PstuiBorderSet]::new('┌', '┐', '└', '┘', '╎', '╎', '╌', '╌') }
            ([PstuiBorderType]::HeavyDoubleDashed) { return [PstuiBorderSet]::new('┏', '┓', '┗', '┛', '╏', '╏', '╍', '╍') }
            ([PstuiBorderType]::LightTripleDashed) { return [PstuiBorderSet]::new('┌', '┐', '└', '┘', '┆', '┆', '┄', '┄') }
            ([PstuiBorderType]::HeavyTripleDashed) { return [PstuiBorderSet]::new('┏', '┓', '┗', '┛', '┇', '┇', '┅', '┅') }
            ([PstuiBorderType]::QuadrantInside) { return [PstuiBorderSet]::new('▗', '▖', '▝', '▘', '▐', '▌', '▄', '▀') }
            ([PstuiBorderType]::QuadrantOutside) { return [PstuiBorderSet]::new('▛', '▜', '▙', '▟', '▌', '▐', '▀', '▄') }
            default { return [PstuiBorderSet]::new('┌', '┐', '└', '┘', '│', '│', '─', '─') }
        }
        return [PstuiBorderSet]::new('┌', '┐', '└', '┘', '│', '│', '─', '─')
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
        if ($null -ne [PstuiSymbols]::ReverseBoxArms) { return }
        $rev = @{}
        foreach ($kvp in [PstuiSymbols]::BoxArms.GetEnumerator()) {
            $key = ($kvp.Value -join ',')
            $rev[$key] = $kvp.Key
        }
        [PstuiSymbols]::ReverseBoxArms = $rev
    }

    static [string] MergeBoxSymbol([string]$prev, [string]$next, [PstuiMergeStrategy]$strategy) {
        if ($strategy -eq [PstuiMergeStrategy]::Replace -or [string]::IsNullOrEmpty($prev) -or $prev -eq ' ') {
            return $next
        }
        [PstuiSymbols]::EnsureReverseBoxMap()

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

        $isFuzzy = ($strategy -eq [PstuiMergeStrategy]::Fuzzy)
        $pNorm = & $normalize $prev $isFuzzy
        $nNorm = & $normalize $next $isFuzzy

        if (-not [PstuiSymbols]::BoxArms.ContainsKey($pNorm) -or -not [PstuiSymbols]::BoxArms.ContainsKey($nNorm)) {
            return $next
        }

        $a1 = [PstuiSymbols]::BoxArms[$pNorm]
        $a2 = [PstuiSymbols]::BoxArms[$nNorm]
        $merged = @(0, 0, 0, 0)
        for ($i = 0; $i -lt 4; $i++) {
            if ($a2[$i] -ne 0) { $merged[$i] = $a2[$i] }
            else { $merged[$i] = $a1[$i] }
        }
        $key = ($merged -join ',')
        if ([PstuiSymbols]::ReverseBoxArms.ContainsKey($key)) {
            return [PstuiSymbols]::ReverseBoxArms[$key]
        }

        if ($isFuzzy) {
            # Harmonize double vs heavy toward the incoming symbol's style.
            $preferDouble = ($a2 -contains 3)
            for ($i = 0; $i -lt 4; $i++) {
                if ($preferDouble -and $merged[$i] -eq 2) { $merged[$i] = 3 }
                elseif ((-not $preferDouble) -and $merged[$i] -eq 3) { $merged[$i] = 2 }
            }
            $key2 = ($merged -join ',')
            if ([PstuiSymbols]::ReverseBoxArms.ContainsKey($key2)) {
                return [PstuiSymbols]::ReverseBoxArms[$key2]
            }
            # Fallback to plain light lines if still unmapped
            for ($i = 0; $i -lt 4; $i++) {
                if ($merged[$i] -gt 0) { $merged[$i] = 1 }
            }
            $key3 = ($merged -join ',')
            if ([PstuiSymbols]::ReverseBoxArms.ContainsKey($key3)) {
                return [PstuiSymbols]::ReverseBoxArms[$key3]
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

    static [string[]] GetSpinnerFrames([PstuiSpinnerStyle]$style, [bool]$unicode) {
        if (-not $unicode -or $style -eq [PstuiSpinnerStyle]::Ascii) {
            return @('|', '/', '-', '\')
        }
        switch ($style) {
            ([PstuiSpinnerStyle]::Dots) { return @('⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏') }
            ([PstuiSpinnerStyle]::Line) { return @('─', '\', '|', '/') }
            ([PstuiSpinnerStyle]::Arc) { return @('◜', '◠', '◝', '◞', '◡', '◟') }
            ([PstuiSpinnerStyle]::Box) { return @('▖', '▘', '▝', '▗') }
            ([PstuiSpinnerStyle]::Arrow) { return @('←', '↖', '↑', '↗', '→', '↘', '↓', '↙') }
            ([PstuiSpinnerStyle]::Bounce) { return @('⠁', '⠂', '⠄', '⡀', '⢀', '⠠', '⠐', '⠈') }
            default { return @('⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏') }
        }
        return @('|', '/', '-', '\')
    }

    # Braille 2x4 subpixel bitmask table (row 0..3, col 0..1)
    hidden static [int[,]]$BrailleBits = [int[,]]::new(4, 2)
    static PstuiSymbols() {
        [PstuiSymbols]::BrailleBits[0, 0] = 0x01
        [PstuiSymbols]::BrailleBits[1, 0] = 0x02
        [PstuiSymbols]::BrailleBits[2, 0] = 0x04
        [PstuiSymbols]::BrailleBits[3, 0] = 0x40
        [PstuiSymbols]::BrailleBits[0, 1] = 0x08
        [PstuiSymbols]::BrailleBits[1, 1] = 0x10
        [PstuiSymbols]::BrailleBits[2, 1] = 0x20
        [PstuiSymbols]::BrailleBits[3, 1] = 0x80
    }
}
