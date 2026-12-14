# Layout constraints and spacing descriptors

class PstuiConstraint {
    [PstuiConstraintKind]$Kind
    [int]$Value
    [int]$Numerator
    [int]$Denominator

    PstuiConstraint([PstuiConstraintKind]$kind, [int]$value) {
        $this.Kind = $kind
        $this.Value = [Math]::Max(0, $value)
        $this.Numerator = 0
        $this.Denominator = 1
    }

    PstuiConstraint([int]$numerator, [int]$denominator) {
        $this.Kind = [PstuiConstraintKind]::Ratio
        $this.Value = 0
        $this.Numerator = [Math]::Max(0, $numerator)
        $this.Denominator = [Math]::Max(1, $denominator)
    }

    static [PstuiConstraint] Min([int]$value) {
        return [PstuiConstraint]::new([PstuiConstraintKind]::Min, $value)
    }

    static [PstuiConstraint] Max([int]$value) {
        return [PstuiConstraint]::new([PstuiConstraintKind]::Max, $value)
    }

    static [PstuiConstraint] Length([int]$value) {
        return [PstuiConstraint]::new([PstuiConstraintKind]::Length, $value)
    }

    static [PstuiConstraint] Percentage([int]$value) {
        return [PstuiConstraint]::new([PstuiConstraintKind]::Percentage, $value)
    }

    static [PstuiConstraint] Ratio([int]$numerator, [int]$denominator) {
        return [PstuiConstraint]::new($numerator, $denominator)
    }

    static [PstuiConstraint] Fill([int]$weight) {
        return [PstuiConstraint]::new([PstuiConstraintKind]::Fill, $weight)
    }

    [string] GetCacheKey() {
        if ($this.Kind -eq [PstuiConstraintKind]::Ratio) {
            return "R:$($this.Numerator)/$($this.Denominator)"
        }
        return "$([int]$this.Kind):$($this.Value)"
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiConstraint]) { return $false }
        return $this.Kind -eq $other.Kind -and
            $this.Value -eq $other.Value -and
            $this.Numerator -eq $other.Numerator -and
            $this.Denominator -eq $other.Denominator
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine([int]$this.Kind, $this.Value, $this.Numerator, $this.Denominator)
    }

    [string] ToString() {
        switch ($this.Kind) {
            ([PstuiConstraintKind]::Ratio) { return "Ratio($($this.Numerator), $($this.Denominator))" }
            default { return "$($this.Kind)($($this.Value))" }
        }
        return ''
    }
}

class PstuiSpacing {
    [int]$Amount
    [bool]$IsOverlap

    PstuiSpacing() {
        $this.Amount = 0
        $this.IsOverlap = $false
    }

    PstuiSpacing([int]$signedSpacing) {
        if ($signedSpacing -lt 0) {
            $this.Amount = -$signedSpacing
            $this.IsOverlap = $true
        }
        else {
            $this.Amount = $signedSpacing
            $this.IsOverlap = $false
        }
    }

    static [PstuiSpacing] Space([int]$amount) {
        return [PstuiSpacing]::new([Math]::Max(0, $amount))
    }

    static [PstuiSpacing] Overlap([int]$amount) {
        return [PstuiSpacing]::new(-[Math]::Max(0, $amount))
    }

    [int] SignedValue() {
        if ($this.IsOverlap) { return -$this.Amount }
        return $this.Amount
    }
}
