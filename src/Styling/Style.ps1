# Incremental Style model supporting foreground/background colors and additive/subtractive modifiers

class PsterminalUiStyle {
    [bool]$HasFg
    [PsterminalUiColor]$Fg
    [bool]$HasBg
    [PsterminalUiColor]$Bg
    [bool]$HasUnderlineColor
    [PsterminalUiColor]$UnderlineColor
    [PsterminalUiModifier]$AddModifier
    [PsterminalUiModifier]$SubModifier

    PsterminalUiStyle() {
        $this.HasFg = $false
        $this.Fg = [PsterminalUiColor]::Reset()
        $this.HasBg = $false
        $this.Bg = [PsterminalUiColor]::Reset()
        $this.HasUnderlineColor = $false
        $this.UnderlineColor = [PsterminalUiColor]::Reset()
        $this.AddModifier = [PsterminalUiModifier]::None
        $this.SubModifier = [PsterminalUiModifier]::None
    }

    static [PsterminalUiStyle] Default() {
        return [PsterminalUiStyle]::new()
    }

    static [PsterminalUiStyle] Reset() {
        $s = [PsterminalUiStyle]::new()
        $s.HasFg = $true
        $s.Fg = [PsterminalUiColor]::Reset()
        $s.HasBg = $true
        $s.Bg = [PsterminalUiColor]::Reset()
        $s.HasUnderlineColor = $true
        $s.UnderlineColor = [PsterminalUiColor]::Reset()
        $s.SubModifier = [PsterminalUiModifier](
            [int][PsterminalUiModifier]::Bold -bor
            [int][PsterminalUiModifier]::Dim -bor
            [int][PsterminalUiModifier]::Italic -bor
            [int][PsterminalUiModifier]::Underlined -bor
            [int][PsterminalUiModifier]::SlowBlink -bor
            [int][PsterminalUiModifier]::RapidBlink -bor
            [int][PsterminalUiModifier]::Reversed -bor
            [int][PsterminalUiModifier]::Hidden -bor
            [int][PsterminalUiModifier]::CrossedOut -bor
            [int][PsterminalUiModifier]::DoubleUnderlined -bor
            [int][PsterminalUiModifier]::UnderCurled -bor
            [int][PsterminalUiModifier]::UnderDotted -bor
            [int][PsterminalUiModifier]::UnderDashed
        )
        return $s
    }

    [PsterminalUiStyle] Clone() {
        $copy = [PsterminalUiStyle]::new()
        $copy.HasFg = $this.HasFg
        $copy.Fg = $this.Fg
        $copy.HasBg = $this.HasBg
        $copy.Bg = $this.Bg
        $copy.HasUnderlineColor = $this.HasUnderlineColor
        $copy.UnderlineColor = $this.UnderlineColor
        $copy.AddModifier = $this.AddModifier
        $copy.SubModifier = $this.SubModifier
        return $copy
    }

    [PsterminalUiStyle] WithFg([PsterminalUiColor]$color) {
        $copy = $this.Clone()
        if ($null -ne $color) {
            $copy.HasFg = $true
            $copy.Fg = $color
        }
        return $copy
    }

    [PsterminalUiStyle] WithBg([PsterminalUiColor]$color) {
        $copy = $this.Clone()
        if ($null -ne $color) {
            $copy.HasBg = $true
            $copy.Bg = $color
        }
        return $copy
    }

    [PsterminalUiStyle] WithUnderlineColor([PsterminalUiColor]$color) {
        $copy = $this.Clone()
        if ($null -ne $color) {
            $copy.HasUnderlineColor = $true
            $copy.UnderlineColor = $color
        }
        return $copy
    }

    [PsterminalUiStyle] WithModifier([PsterminalUiModifier]$modifier) {
        $copy = $this.Clone()
        $copy.AddModifier = [PsterminalUiModifier]([int]$copy.AddModifier -bor [int]$modifier)
        $copy.SubModifier = [PsterminalUiModifier]([int]$copy.SubModifier -band (-bnot [int]$modifier))
        return $copy
    }

    [PsterminalUiStyle] WithoutModifier([PsterminalUiModifier]$modifier) {
        $copy = $this.Clone()
        $copy.AddModifier = [PsterminalUiModifier]([int]$copy.AddModifier -band (-bnot [int]$modifier))
        $copy.SubModifier = [PsterminalUiModifier]([int]$copy.SubModifier -bor [int]$modifier)
        return $copy
    }

    [PsterminalUiStyle] Patch([PsterminalUiStyle]$other) {
        if ($null -eq $other) { return $this.Clone() }
        $result = $this.Clone()
        if ($other.HasFg) {
            $result.HasFg = $true
            $result.Fg = $other.Fg
        }
        if ($other.HasBg) {
            $result.HasBg = $true
            $result.Bg = $other.Bg
        }
        if ($other.HasUnderlineColor) {
            $result.HasUnderlineColor = $true
            $result.UnderlineColor = $other.UnderlineColor
        }
        $otherSub = [int]$other.SubModifier
        $otherAdd = [int]$other.AddModifier
        $result.AddModifier = [PsterminalUiModifier](([int]$this.AddModifier -band (-bnot $otherSub)) -bor $otherAdd)
        $result.SubModifier = [PsterminalUiModifier](([int]$this.SubModifier -band (-bnot $otherAdd)) -bor $otherSub)
        return $result
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PsterminalUiStyle]) { return $false }
        if ($this.HasFg -ne $other.HasFg) { return $false }
        if ($this.HasFg -and (-not $this.Fg.Equals($other.Fg))) { return $false }
        if ($this.HasBg -ne $other.HasBg) { return $false }
        if ($this.HasBg -and (-not $this.Bg.Equals($other.Bg))) { return $false }
        if ($this.HasUnderlineColor -ne $other.HasUnderlineColor) { return $false }
        if ($this.HasUnderlineColor -and (-not $this.UnderlineColor.Equals($other.UnderlineColor))) { return $false }
        return $this.AddModifier -eq $other.AddModifier -and $this.SubModifier -eq $other.SubModifier
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine(
            $this.HasFg,
            $(if ($this.HasFg) { $this.Fg.GetHashCode() } else { 0 }),
            $this.HasBg,
            $(if ($this.HasBg) { $this.Bg.GetHashCode() } else { 0 }),
            [int]$this.AddModifier,
            [int]$this.SubModifier
        )
    }
}
