# Layout constraints and spacing descriptors

class PsterminalUiConstraint {
    [PsterminalUiConstraintKind]$Kind
    [int]$Value
    [int]$Numerator
    [int]$Denominator

    PsterminalUiConstraint([PsterminalUiConstraintKind]$kind, [int]$value) {
        $this.Kind = $kind
        $this.Value = [Math]::Max(0, $value)
        $this.Numerator = 0
        $this.Denominator = 1
    }

    PsterminalUiConstraint([int]$numerator, [int]$denominator) {
        $this.Kind = [PsterminalUiConstraintKind]::Ratio
        $this.Value = 0
        $this.Numerator = [Math]::Max(0, $numerator)
        $this.Denominator = [Math]::Max(1, $denominator)
    }

    static [PsterminalUiConstraint] Min([int]$value) {
        return [PsterminalUiConstraint]::new([PsterminalUiConstraintKind]::Min, $value)
    }

    static [PsterminalUiConstraint] Max([int]$value) {
        return [PsterminalUiConstraint]::new([PsterminalUiConstraintKind]::Max, $value)
    }

    static [PsterminalUiConstraint] Length([int]$value) {
        return [PsterminalUiConstraint]::new([PsterminalUiConstraintKind]::Length, $value)
    }

    static [PsterminalUiConstraint] Percentage([int]$value) {
        return [PsterminalUiConstraint]::new([PsterminalUiConstraintKind]::Percentage, $value)
    }

    static [PsterminalUiConstraint] Ratio([int]$numerator, [int]$denominator) {
        return [PsterminalUiConstraint]::new($numerator, $denominator)
    }

    static [PsterminalUiConstraint] Fill([int]$weight) {
        return [PsterminalUiConstraint]::new([PsterminalUiConstraintKind]::Fill, $weight)
    }

    [string] GetCacheKey() {
        if ($this.Kind -eq [PsterminalUiConstraintKind]::Ratio) {
            return "R:$($this.Numerator)/$($this.Denominator)"
        }
        return "$([int]$this.Kind):$($this.Value)"
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PsterminalUiConstraint]) { return $false }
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
            ([PsterminalUiConstraintKind]::Ratio) { return "Ratio($($this.Numerator), $($this.Denominator))" }
            default { return "$($this.Kind)($($this.Value))" }
        }
        return ''
    }
}

class PsterminalUiSpacing {
    [int]$Amount
    [bool]$IsOverlap

    PsterminalUiSpacing() {
        $this.Amount = 0
        $this.IsOverlap = $false
    }

    PsterminalUiSpacing([int]$signedSpacing) {
        if ($signedSpacing -lt 0) {
            $this.Amount = -$signedSpacing
            $this.IsOverlap = $true
        }
        else {
            $this.Amount = $signedSpacing
            $this.IsOverlap = $false
        }
    }

    static [PsterminalUiSpacing] Space([int]$amount) {
        return [PsterminalUiSpacing]::new([Math]::Max(0, $amount))
    }

    static [PsterminalUiSpacing] Overlap([int]$amount) {
        return [PsterminalUiSpacing]::new(-[Math]::Max(0, $amount))
    }

    [int] SignedValue() {
        if ($this.IsOverlap) { return -$this.Amount }
        return $this.Amount
    }
}
