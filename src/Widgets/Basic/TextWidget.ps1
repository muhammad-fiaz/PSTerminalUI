# Text and Paragraph widgets with wrapping, trimming, alignment, scrolling, and Block framing

class PstuiTextWidget : PstuiWidget {
    [PstuiText]$Text
    [PstuiAlignment]$Alignment

    PstuiTextWidget() : base() {
        $this.Text = [PstuiText]::new()
        $this.Alignment = [PstuiAlignment]::Left
    }

    PstuiTextWidget([object]$content) : base() {
        $this.Text = [PstuiText]::From($content)
        $this.Alignment = if ($this.Text.HasAlignment) { $this.Text.Alignment } else { [PstuiAlignment]::Left }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $baseStyle = $this.Style.Patch($this.Text.Style)
        $buffer.SetStyle($clipped, $baseStyle)
        $maxLines = [Math]::Min($this.Text.Lines.Count, $clipped.Height)

        for ($i = 0; $i -lt $maxLines; $i++) {
            $line = $this.Text.Lines[$i]
            $lineRect = [PstuiRect]::new($clipped.X, $clipped.Y + $i, $clipped.Width, 1)
            $lineCopy = [PstuiLine]::new($line.Spans.ToArray())
            $lineCopy.Style = $line.Style
            $lineCopy.HasAlignment = $true
            $lineCopy.Alignment = if ($line.HasAlignment) { $line.Alignment } elseif ($this.Text.HasAlignment) { $this.Text.Alignment } else { $this.Alignment }
            $buffer.RenderTextLine($lineCopy, $lineRect, $baseStyle)
        }
    }
}

class PstuiParagraph : PstuiWidget {
    [PstuiText]$Text
    [PstuiBlock]$Block
    [bool]$Wrap
    [bool]$Trim
    [PstuiAlignment]$Alignment
    [int]$ScrollY
    [int]$ScrollX

    PstuiParagraph() : base() {
        $this.Text = [PstuiText]::new()
        $this.Block = $null
        $this.Wrap = $false
        $this.Trim = $true
        $this.Alignment = [PstuiAlignment]::Left
        $this.ScrollY = 0
        $this.ScrollX = 0
    }

    PstuiParagraph([object]$content) : base() {
        $this.Text = [PstuiText]::From($content)
        $this.Block = $null
        $this.Wrap = $false
        $this.Trim = $true
        $this.Alignment = if ($this.Text.HasAlignment) { $this.Text.Alignment } else { [PstuiAlignment]::Left }
        $this.ScrollY = 0
        $this.ScrollX = 0
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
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

        [System.Collections.Generic.List[hashtable]]$wrapped = $null
        if ($this.Wrap) {
            $wrapped = [PstuiTextReflow]::WrapLines($this.Text, $inner.Width, $this.Trim, $this.Alignment)
        }
        else {
            $wrapped = [PstuiTextReflow]::TruncateLines($this.Text, $inner.Width, [Math]::Max(0, $this.ScrollX), $this.Alignment)
        }

        $startRow = [Math]::Max(0, $this.ScrollY)
        $yOffset = 0
        for ($i = $startRow; $i -lt $wrapped.Count; $i++) {
            if ($yOffset -ge $inner.Height) { break }
            $rowInfo = $wrapped[$i]
            $rowW = [int]$rowInfo.Width
            $align = [PstuiAlignment]$rowInfo.Alignment

            $xStart = $inner.X
            if ($rowW -lt $inner.Width) {
                switch ($align) {
                    ([PstuiAlignment]::Center) { $xStart = $inner.X + [int][Math]::Floor(($inner.Width - $rowW) / 2.0) }
                    ([PstuiAlignment]::Right) { $xStart = $inner.X + ($inner.Width - $rowW) }
                }
            }

            $curX = $xStart
            $y = $inner.Y + $yOffset
            foreach ($g in $rowInfo.Graphemes) {
                if ($curX + $g.Width -gt $inner.Right()) { break }
                if ($g.Width -le 0) {
                    if ($curX -gt $xStart) {
                        $prev = $buffer.TryGetCell($curX - 1, $y)
                        if ($null -ne $prev) { $null = $prev.AppendSymbol($g.Symbol) }
                    }
                    continue
                }
                $cell = $buffer.TryGetCell($curX, $y)
                if ($null -ne $cell) {
                    $null = $cell.SetSymbol($g.Symbol).SetStyle($this.Style.Patch($g.Style))
                    for ($k = 1; $k -lt $g.Width; $k++) {
                        $t = $buffer.TryGetCell($curX + $k, $y)
                        if ($null -ne $t) { $t.Reset() }
                    }
                }
                $curX += $g.Width
            }
            $yOffset++
        }
    }
}

