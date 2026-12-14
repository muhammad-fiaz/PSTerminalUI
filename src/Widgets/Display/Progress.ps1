# ProgressBar and Gauge widgets with ASCII and 1/8th Unicode block precision

class PsterminalUiProgressBar : PsterminalUiWidget {
    [double]$Ratio
    [string]$Label
    [bool]$ShowPercentage
    [bool]$UseUnicode
    [PsterminalUiStyle]$BarStyle
    [PsterminalUiStyle]$TrackStyle
    [string]$FilledChar
    [string]$EmptyChar

    PsterminalUiProgressBar() : base() {
        $this.Ratio = 0.0
        $this.Label = ''
        $this.ShowPercentage = $true
        $this.UseUnicode = $true
        $this.BarStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan))
        $this.TrackStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.FilledChar = ''
        $this.EmptyChar = ''
    }

    [void] SetPercent([double]$percent) {
        $this.Ratio = [Math]::Clamp($percent / 100.0, 0.0, 1.0)
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $r = [Math]::Clamp($this.Ratio, 0.0, 1.0)
        $pctText = "$([int][Math]::Round($r * 100.0))%"
        $labelText = if (-not [string]::IsNullOrEmpty($this.Label)) {
            if ($this.ShowPercentage) { "$($this.Label) $pctText" } else { $this.Label }
        }
        elseif ($this.ShowPercentage) {
            $pctText
        }
        else { '' }

        $y = $clipped.Y
        $labelSpace = if ($labelText.Length -gt 0 -and $clipped.Width -gt ($labelText.Length + 3)) { $labelText.Length + 1 } else { 0 }
        $barWidth = [Math]::Max(1, $clipped.Width - $labelSpace)

        $fillChar = if (-not [string]::IsNullOrEmpty($this.FilledChar)) { $this.FilledChar } elseif ($this.UseUnicode) { '█' } else { '#' }
        $empChar = if (-not [string]::IsNullOrEmpty($this.EmptyChar)) { $this.EmptyChar } elseif ($this.UseUnicode) { '░' } else { '-' }

        $exactFilled = $barWidth * $r
        $fullCount = [int][Math]::Floor($exactFilled)
        $frac = $exactFilled - $fullCount
        $fractions = [PsterminalUiSymbols]::GetHorizontalBlockFractions($this.UseUnicode)

        for ($i = 0; $i -lt $barWidth; $i++) {
            $cell = $buffer.TryGetCell($clipped.X + $i, $y)
            if ($null -eq $cell) { continue }
            if ($i -lt $fullCount) {
                $null = $cell.SetSymbol($fillChar).SetStyle($this.Style.Patch($this.BarStyle))
            }
            elseif ($i -eq $fullCount -and $this.UseUnicode -and $frac -gt 0.05 -and [string]::IsNullOrEmpty($this.FilledChar)) {
                $idx = [Math]::Clamp([int][Math]::Round($frac * 8.0), 1, 8)
                $null = $cell.SetSymbol($fractions[$idx]).SetStyle($this.Style.Patch($this.BarStyle))
            }
            else {
                $null = $cell.SetSymbol($empChar).SetStyle($this.Style.Patch($this.TrackStyle))
            }
        }

        if ($labelSpace -gt 0) {
            $null = $buffer.SetStringN($clipped.X + $barWidth + 1, $y, $labelText, $labelSpace - 1, $this.Style)
        }
    }
}

class PsterminalUiGauge : PsterminalUiWidget {
    [PsterminalUiBlock]$Block
    [double]$Ratio
    [string]$Label
    [bool]$UseUnicode
    [PsterminalUiStyle]$GaugeStyle

    PsterminalUiGauge() : base() {
        $this.Block = $null
        $this.Ratio = 0.0
        $this.Label = ''
        $this.UseUnicode = $false
        $this.GaugeStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan))
    }

    [void] SetPercent([double]$percent) {
        $this.Ratio = [Math]::Clamp($percent / 100.0, 0.0, 1.0)
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty()) { return }

        $buffer.SetStyle($inner, $this.GaugeStyle)
        $r = [Math]::Clamp($this.Ratio, 0.0, 1.0)
        $labelText = if (-not [string]::IsNullOrEmpty($this.Label)) { $this.Label } else { "$([int][Math]::Round($r * 100.0))%" }
        $labelW = [Math]::Min($inner.Width, [PsterminalUiUnicode]::GetDisplayWidth($labelText))
        $labelCol = $inner.Left() + [int][Math]::Floor(($inner.Width - $labelW) / 2.0)
        $labelRow = $inner.Top() + [int][Math]::Floor($inner.Height / 2.0)

        $filledWidth = $inner.Width * $r
        $endX = if ($this.UseUnicode) {
            $inner.Left() + [int][Math]::Floor($filledWidth)
        }
        else {
            $inner.Left() + [int][Math]::Round($filledWidth)
        }
        $fractions = [PsterminalUiSymbols]::GetHorizontalBlockFractions($this.UseUnicode)
        $fullSym = if ($this.UseUnicode) { '█' } else { '█' }

        for ($y = $inner.Top(); $y -lt $inner.Bottom(); $y++) {
            for ($x = $inner.Left(); $x -lt $endX; $x++) {
                $c = $buffer.TryGetCell($x, $y)
                if ($null -ne $c) { $null = $c.SetSymbol($fullSym) }
            }
            if ($this.UseUnicode -and $endX -lt $inner.Right() -and $r -lt 1.0) {
                $rem = $filledWidth - [Math]::Floor($filledWidth)
                $idx = [Math]::Clamp([int][Math]::Floor($rem * 8.0), 0, 8)
                if ($idx -gt 0) {
                    $c = $buffer.TryGetCell($endX, $y)
                    if ($null -ne $c) { $null = $c.SetSymbol($fractions[$idx]) }
                }
            }
        }

        # Render centered label, inverting fg/bg over filled cells for crisp contrast
        $curX = $labelCol
        foreach ($g in [PsterminalUiUnicode]::GetGraphemes($labelText)) {
            $gw = [Math]::Max(1, [PsterminalUiUnicode]::GetGraphemeWidth($g))
            if (($curX + $gw) -gt $inner.Right()) { break }
            $cell = $buffer.TryGetCell($curX, $labelRow)
            if ($null -ne $cell) {
                $null = $cell.SetSymbol($g)
                if ($curX -lt $endX) {
                    # Swap fg/bg inside filled region if colors are defined, or apply reversed modifier
                    $null = $cell.SetStyle([PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Reversed))
                }
            }
            $curX += $gw
        }
    }
}
