# Incremental Style model supporting foreground/background colors and additive/subtractive modifiers

class PstuiStyle {
    [bool]$HasFg
    [PstuiColor]$Fg
    [bool]$HasBg
    [PstuiColor]$Bg
    [bool]$HasUnderlineColor
    [PstuiColor]$UnderlineColor
    [PstuiModifier]$AddModifier
    [PstuiModifier]$SubModifier

    PstuiStyle() {
        $this.HasFg = $false
        $this.Fg = [PstuiColor]::Reset()
        $this.HasBg = $false
        $this.Bg = [PstuiColor]::Reset()
        $this.HasUnderlineColor = $false
        $this.UnderlineColor = [PstuiColor]::Reset()
        $this.AddModifier = [PstuiModifier]::None
        $this.SubModifier = [PstuiModifier]::None
    }

    static [PstuiStyle] Default() {
        return [PstuiStyle]::new()
    }

    static [PstuiStyle] Reset() {
        $s = [PstuiStyle]::new()
        $s.HasFg = $true
        $s.Fg = [PstuiColor]::Reset()
        $s.HasBg = $true
        $s.Bg = [PstuiColor]::Reset()
        $s.HasUnderlineColor = $true
        $s.UnderlineColor = [PstuiColor]::Reset()
        $s.SubModifier = [PstuiModifier](
            [int][PstuiModifier]::Bold -bor
            [int][PstuiModifier]::Dim -bor
            [int][PstuiModifier]::Italic -bor
            [int][PstuiModifier]::Underlined -bor
            [int][PstuiModifier]::SlowBlink -bor
            [int][PstuiModifier]::RapidBlink -bor
            [int][PstuiModifier]::Reversed -bor
            [int][PstuiModifier]::Hidden -bor
            [int][PstuiModifier]::CrossedOut -bor
            [int][PstuiModifier]::DoubleUnderlined -bor
            [int][PstuiModifier]::UnderCurled -bor
            [int][PstuiModifier]::UnderDotted -bor
            [int][PstuiModifier]::UnderDashed
        )
        return $s
    }

    [PstuiStyle] Clone() {
        $copy = [PstuiStyle]::new()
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

    [PstuiStyle] WithFg([PstuiColor]$color) {
        $copy = $this.Clone()
        if ($null -ne $color) {
            $copy.HasFg = $true
            $copy.Fg = $color
        }
        return $copy
    }

    [PstuiStyle] WithBg([PstuiColor]$color) {
        $copy = $this.Clone()
        if ($null -ne $color) {
            $copy.HasBg = $true
            $copy.Bg = $color
        }
        return $copy
    }

    [PstuiStyle] WithUnderlineColor([PstuiColor]$color) {
        $copy = $this.Clone()
        if ($null -ne $color) {
            $copy.HasUnderlineColor = $true
            $copy.UnderlineColor = $color
        }
        return $copy
    }

    [PstuiStyle] WithModifier([PstuiModifier]$modifier) {
        $copy = $this.Clone()
        $copy.AddModifier = [PstuiModifier]([int]$copy.AddModifier -bor [int]$modifier)
        $copy.SubModifier = [PstuiModifier]([int]$copy.SubModifier -band (-bnot [int]$modifier))
        return $copy
    }

    [PstuiStyle] WithoutModifier([PstuiModifier]$modifier) {
        $copy = $this.Clone()
        $copy.AddModifier = [PstuiModifier]([int]$copy.AddModifier -band (-bnot [int]$modifier))
        $copy.SubModifier = [PstuiModifier]([int]$copy.SubModifier -bor [int]$modifier)
        return $copy
    }

    [PstuiStyle] Patch([PstuiStyle]$other) {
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
        $result.AddModifier = [PstuiModifier](([int]$this.AddModifier -band (-bnot $otherSub)) -bor $otherAdd)
        $result.SubModifier = [PstuiModifier](([int]$this.SubModifier -band (-bnot $otherAdd)) -bor $otherSub)
        return $result
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiStyle]) { return $false }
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
