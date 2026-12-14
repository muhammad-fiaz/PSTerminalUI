# Terminal cell representation with grapheme storage, style attributes, width caching, and diff options

class PsterminalUiCell {
    [string]$Symbol
    [PsterminalUiColor]$Fg
    [PsterminalUiColor]$Bg
    [PsterminalUiColor]$UnderlineColor
    [PsterminalUiModifier]$Modifier
    [PsterminalUiCellDiffOption]$DiffOption
    [int]$ForcedWidth
    hidden [int]$CachedWidth

    PsterminalUiCell() {
        $this.Symbol = ' '
        $this.Fg = [PsterminalUiColor]::Reset()
        $this.Bg = [PsterminalUiColor]::Reset()
        $this.UnderlineColor = [PsterminalUiColor]::Reset()
        $this.Modifier = [PsterminalUiModifier]::None
        $this.DiffOption = [PsterminalUiCellDiffOption]::None
        $this.ForcedWidth = 0
        $this.CachedWidth = 1
    }

    PsterminalUiCell([string]$symbol) {
        $this.Symbol = if ([string]::IsNullOrEmpty($symbol)) { ' ' } else { $symbol }
        $this.Fg = [PsterminalUiColor]::Reset()
        $this.Bg = [PsterminalUiColor]::Reset()
        $this.UnderlineColor = [PsterminalUiColor]::Reset()
        $this.Modifier = [PsterminalUiModifier]::None
        $this.DiffOption = [PsterminalUiCellDiffOption]::None
        $this.ForcedWidth = 0
        $this.CachedWidth = -1
    }

    [PsterminalUiCell] Clone() {
        $copy = [PsterminalUiCell]::new()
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
        $this.Fg = [PsterminalUiColor]::Reset()
        $this.Bg = [PsterminalUiColor]::Reset()
        $this.UnderlineColor = [PsterminalUiColor]::Reset()
        $this.Modifier = [PsterminalUiModifier]::None
        $this.DiffOption = [PsterminalUiCellDiffOption]::None
        $this.ForcedWidth = 0
        $this.CachedWidth = 1
    }

    [void] CopyFrom([PsterminalUiCell]$other) {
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

    [PsterminalUiCell] SetSymbol([string]$symbol) {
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

    [PsterminalUiCell] SetChar([char]$ch) {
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

    [PsterminalUiCell] AppendSymbol([string]$zeroWidthSymbol) {
        if (-not [string]::IsNullOrEmpty($zeroWidthSymbol)) {
            $this.Symbol = $this.Symbol + $zeroWidthSymbol
            $this.CachedWidth = -1
        }
        return $this
    }

    [PsterminalUiCell] MergeSymbol([string]$symbol, [PsterminalUiMergeStrategy]$strategy) {
        $merged = [PsterminalUiSymbols]::MergeBoxSymbol($this.Symbol, $symbol, $strategy)
        return $this.SetSymbol($merged)
    }

    [PsterminalUiCell] SetStyle([PsterminalUiStyle]$style) {
        if ($null -eq $style) { return $this }
        if ($style.HasFg) { $this.Fg = $style.Fg }
        if ($style.HasBg) { $this.Bg = $style.Bg }
        if ($style.HasUnderlineColor) { $this.UnderlineColor = $style.UnderlineColor }
        $addBits = [int]$style.AddModifier
        $subBits = [int]$style.SubModifier
        $this.Modifier = [PsterminalUiModifier](([int]$this.Modifier -band (-bnot $subBits)) -bor $addBits)
        return $this
    }

    [PsterminalUiStyle] GetStyle() {
        $s = [PsterminalUiStyle]::new()
        $s.HasFg = $true
        $s.Fg = $this.Fg
        $s.HasBg = $true
        $s.Bg = $this.Bg
        $s.HasUnderlineColor = $true
        $s.UnderlineColor = $this.UnderlineColor
        $s.AddModifier = $this.Modifier
        $s.SubModifier = [PsterminalUiModifier]::None
        return $s
    }

    [int] CellWidth() {
        if ($this.DiffOption -eq [PsterminalUiCellDiffOption]::ForcedWidth -and $this.ForcedWidth -gt 0) {
            return $this.ForcedWidth
        }
        if ($this.CachedWidth -lt 0) {
            $this.CachedWidth = [PsterminalUiUnicode]::GetDisplayWidth($this.Symbol)
        }
        return $this.CachedWidth
    }

    [bool] EqualsCell([PsterminalUiCell]$other) {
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

