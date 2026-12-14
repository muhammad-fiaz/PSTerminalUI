# Terminal cell representation with grapheme storage, style attributes, width caching, and diff options

class PstuiCell {
    [string]$Symbol
    [PstuiColor]$Fg
    [PstuiColor]$Bg
    [PstuiColor]$UnderlineColor
    [PstuiModifier]$Modifier
    [PstuiCellDiffOption]$DiffOption
    [int]$ForcedWidth
    hidden [int]$CachedWidth

    PstuiCell() {
        $this.Symbol = ' '
        $this.Fg = [PstuiColor]::Reset()
        $this.Bg = [PstuiColor]::Reset()
        $this.UnderlineColor = [PstuiColor]::Reset()
        $this.Modifier = [PstuiModifier]::None
        $this.DiffOption = [PstuiCellDiffOption]::None
        $this.ForcedWidth = 0
        $this.CachedWidth = 1
    }

    PstuiCell([string]$symbol) {
        $this.Symbol = if ([string]::IsNullOrEmpty($symbol)) { ' ' } else { $symbol }
        $this.Fg = [PstuiColor]::Reset()
        $this.Bg = [PstuiColor]::Reset()
        $this.UnderlineColor = [PstuiColor]::Reset()
        $this.Modifier = [PstuiModifier]::None
        $this.DiffOption = [PstuiCellDiffOption]::None
        $this.ForcedWidth = 0
        $this.CachedWidth = -1
    }

    [PstuiCell] Clone() {
        $copy = [PstuiCell]::new()
        $copy.Symbol = $this.Symbol
        $copy.Fg = $this.Fg
        $copy.Bg = $this.Bg
        $copy.UnderlineColor = $this.UnderlineColor
        $copy.Modifier = $this.Modifier
        $copy.DiffOption = $this.DiffOption
        $copy.ForcedWidth = $this.ForcedWidth
        $copy.CachedWidth = $this.CachedWidth
        return $copy
    }

    [void] Reset() {
        $this.Symbol = ' '
        $this.Fg = [PstuiColor]::Reset()
        $this.Bg = [PstuiColor]::Reset()
        $this.UnderlineColor = [PstuiColor]::Reset()
        $this.Modifier = [PstuiModifier]::None
        $this.DiffOption = [PstuiCellDiffOption]::None
        $this.ForcedWidth = 0
        $this.CachedWidth = 1
    }

    [void] CopyFrom([PstuiCell]$other) {
        if ($null -eq $other) { return }
        $this.Symbol = $other.Symbol
        $this.Fg = $other.Fg
        $this.Bg = $other.Bg
        $this.UnderlineColor = $other.UnderlineColor
        $this.Modifier = $other.Modifier
        $this.DiffOption = $other.DiffOption
        $this.ForcedWidth = $other.ForcedWidth
        $this.CachedWidth = $other.CachedWidth
    }

    [PstuiCell] SetSymbol([string]$symbol) {
        if ([string]::IsNullOrEmpty($symbol)) {
            $this.Symbol = ' '
            $this.CachedWidth = 1
        }
        else {
            $this.Symbol = $symbol
            if ($symbol.Length -eq 1 -and [int]$symbol[0] -ge 0x20 -and [int]$symbol[0] -le 0x7E) {
                $this.CachedWidth = 1
            }
            else {
                $this.CachedWidth = -1
            }
        }
        return $this
    }

    [PstuiCell] SetChar([char]$ch) {
        $this.Symbol = [string]$ch
        $code = [int]$ch
        if ($code -ge 0x20 -and $code -le 0x7E) {
            $this.CachedWidth = 1
        }
        else {
            $this.CachedWidth = -1
        }
        return $this
    }

    [PstuiCell] AppendSymbol([string]$zeroWidthSymbol) {
        if (-not [string]::IsNullOrEmpty($zeroWidthSymbol)) {
            $this.Symbol = $this.Symbol + $zeroWidthSymbol
            $this.CachedWidth = -1
        }
        return $this
    }

    [PstuiCell] MergeSymbol([string]$symbol, [PstuiMergeStrategy]$strategy) {
        $merged = [PstuiSymbols]::MergeBoxSymbol($this.Symbol, $symbol, $strategy)
        return $this.SetSymbol($merged)
    }

    [PstuiCell] SetStyle([PstuiStyle]$style) {
        if ($null -eq $style) { return $this }
        if ($style.HasFg) { $this.Fg = $style.Fg }
        if ($style.HasBg) { $this.Bg = $style.Bg }
        if ($style.HasUnderlineColor) { $this.UnderlineColor = $style.UnderlineColor }
        $addBits = [int]$style.AddModifier
        $subBits = [int]$style.SubModifier
        $this.Modifier = [PstuiModifier](([int]$this.Modifier -band (-bnot $subBits)) -bor $addBits)
        return $this
    }

    [PstuiStyle] GetStyle() {
        $s = [PstuiStyle]::new()
        $s.HasFg = $true
        $s.Fg = $this.Fg
        $s.HasBg = $true
        $s.Bg = $this.Bg
        $s.HasUnderlineColor = $true
        $s.UnderlineColor = $this.UnderlineColor
        $s.AddModifier = $this.Modifier
        $s.SubModifier = [PstuiModifier]::None
        return $s
    }

    [int] CellWidth() {
        if ($this.DiffOption -eq [PstuiCellDiffOption]::ForcedWidth -and $this.ForcedWidth -gt 0) {
            return $this.ForcedWidth
        }
        if ($this.CachedWidth -lt 0) {
            $this.CachedWidth = [PstuiUnicode]::GetDisplayWidth($this.Symbol)
        }
        return $this.CachedWidth
    }

    [bool] EqualsCell([PstuiCell]$other) {
        if ($null -eq $other) { return $false }
        if ($this.Symbol -cne $other.Symbol) { return $false }
        if ($this.Modifier -ne $other.Modifier) { return $false }
        if ($this.DiffOption -ne $other.DiffOption) { return $false }
        if ($this.ForcedWidth -ne $other.ForcedWidth) { return $false }
        if (-not ([object]::ReferenceEquals($this.Fg, $other.Fg) -or $this.Fg.Equals($other.Fg))) { return $false }
        if (-not ([object]::ReferenceEquals($this.Bg, $other.Bg) -or $this.Bg.Equals($other.Bg))) { return $false }
        if (-not ([object]::ReferenceEquals($this.UnderlineColor, $other.UnderlineColor) -or $this.UnderlineColor.Equals($other.UnderlineColor))) { return $false }
        return $true
    }
}

