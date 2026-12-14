# Spacer and Separator widgets

class PsterminalUiSpacer : PsterminalUiWidget {
    [int]$Size

    PsterminalUiSpacer() : base() {
        $this.Size = 1
    }

    PsterminalUiSpacer([int]$size) : base() {
        $this.Size = [Math]::Max(0, $size)
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if (-not $clipped.IsEmpty() -and ($this.Style.HasBg -or $this.Style.HasFg)) {
            $buffer.SetStyle($clipped, $this.Style)
        }
    }
}

class PsterminalUiSeparator : PsterminalUiWidget {
    [PsterminalUiOrientation]$Orientation
    [string]$Label
    [PsterminalUiAlignment]$LabelAlignment
    [string]$Symbol
    [PsterminalUiStyle]$LabelStyle
    [bool]$Unicode

    PsterminalUiSeparator() : base() {
        $this.Orientation = [PsterminalUiOrientation]::Horizontal
        $this.Label = ''
        $this.LabelAlignment = [PsterminalUiAlignment]::Center
        $this.Symbol = ''
        $this.LabelStyle = [PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Bold)
        $this.Unicode = $true
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        if ($this.Orientation -eq [PsterminalUiOrientation]::Vertical) {
            $sym = if (-not [string]::IsNullOrEmpty($this.Symbol)) { $this.Symbol } elseif ($this.Unicode) { '│' } else { '|' }
            $x = $clipped.X
            for ($y = $clipped.Top(); $y -lt $clipped.Bottom(); $y++) {
                $cell = $buffer.TryGetCell($x, $y)
                if ($null -ne $cell) { $null = $cell.SetSymbol($sym).SetStyle($this.Style) }
            }
            return
        }

        $sym = if (-not [string]::IsNullOrEmpty($this.Symbol)) { $this.Symbol } elseif ($this.Unicode) { '─' } else { '-' }
        $y = $clipped.Y
        for ($x = $clipped.Left(); $x -lt $clipped.Right(); $x++) {
            $cell = $buffer.TryGetCell($x, $y)
            if ($null -ne $cell) { $null = $cell.SetSymbol($sym).SetStyle($this.Style) }
        }

        if (-not [string]::IsNullOrWhiteSpace($this.Label) -and $clipped.Width -ge 4) {
            $padded = " $($this.Label.Trim()) "
            $lw = [Math]::Min([PsterminalUiUnicode]::GetDisplayWidth($padded), $clipped.Width)
            $lx = switch ($this.LabelAlignment) {
                ([PsterminalUiAlignment]::Left) { $clipped.X + [Math]::Min(1, $clipped.Width - $lw) }
                ([PsterminalUiAlignment]::Right) { $clipped.Right() - $lw - [Math]::Min(1, $clipped.Width - $lw) }
                default { $clipped.X + [int][Math]::Floor(($clipped.Width - $lw) / 2.0) }
            }
            $null = $buffer.SetStringN($lx, $y, $padded, $lw, $this.Style.Patch($this.LabelStyle))
        }
    }
}
