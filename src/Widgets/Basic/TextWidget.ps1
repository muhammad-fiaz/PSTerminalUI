# Text and Paragraph widgets with wrapping, trimming, alignment, scrolling, and Block framing

class PsterminalUiTextWidget : PsterminalUiWidget {
    [PsterminalUiText]$Text
    [PsterminalUiAlignment]$Alignment

    PsterminalUiTextWidget() : base() {
        $this.Text = [PsterminalUiText]::new()
        $this.Alignment = [PsterminalUiAlignment]::Left
    }

    PsterminalUiTextWidget([object]$content) : base() {
        $this.Text = [PsterminalUiText]::From($content)
        $this.Alignment = if ($this.Text.HasAlignment) { $this.Text.Alignment } else { [PsterminalUiAlignment]::Left }
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $baseStyle = $this.Style.Patch($this.Text.Style)
        $buffer.SetStyle($clipped, $baseStyle)
        $maxLines = [Math]::Min($this.Text.Lines.Count, $clipped.Height)

        for ($i = 0; $i -lt $maxLines; $i++) {
            $line = $this.Text.Lines[$i]
            $lineRect = [PsterminalUiRect]::new($clipped.X, $clipped.Y + $i, $clipped.Width, 1)
            $lineCopy = [PsterminalUiLine]::new($line.Spans.ToArray())
            $lineCopy.Style = $line.Style
            $lineCopy.HasAlignment = $true
            $lineCopy.Alignment = if ($line.HasAlignment) { $line.Alignment } elseif ($this.Text.HasAlignment) { $this.Text.Alignment } else { $this.Alignment }
            $buffer.RenderTextLine($lineCopy, $lineRect, $baseStyle)
        }
    }
}

class PsterminalUiParagraph : PsterminalUiWidget {
    [PsterminalUiText]$Text
    [PsterminalUiBlock]$Block
    [bool]$Wrap
    [bool]$Trim
    [PsterminalUiAlignment]$Alignment
    [int]$ScrollY
    [int]$ScrollX

    PsterminalUiParagraph() : base() {
        $this.Text = [PsterminalUiText]::new()
        $this.Block = $null
        $this.Wrap = $false
        $this.Trim = $true
        $this.Alignment = [PsterminalUiAlignment]::Left
        $this.ScrollY = 0
        $this.ScrollX = 0
    }

    PsterminalUiParagraph([object]$content) : base() {
        $this.Text = [PsterminalUiText]::From($content)
        $this.Block = $null
        $this.Wrap = $false
        $this.Trim = $true
        $this.Alignment = if ($this.Text.HasAlignment) { $this.Text.Alignment } else { [PsterminalUiAlignment]::Left }
        $this.ScrollY = 0
        $this.ScrollX = 0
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

        [System.Collections.Generic.List[hashtable]]$wrapped = $null
        if ($this.Wrap) {
            $wrapped = [PsterminalUiTextReflow]::WrapLines($this.Text, $inner.Width, $this.Trim, $this.Alignment)
        }
        else {
            $wrapped = [PsterminalUiTextReflow]::TruncateLines($this.Text, $inner.Width, [Math]::Max(0, $this.ScrollX), $this.Alignment)
        }

        $startRow = [Math]::Max(0, $this.ScrollY)
        $yOffset = 0
        for ($i = $startRow; $i -lt $wrapped.Count; $i++) {
            if ($yOffset -ge $inner.Height) { break }
            $rowInfo = $wrapped[$i]
            $rowW = [int]$rowInfo.Width
            $align = [PsterminalUiAlignment]$rowInfo.Alignment

            $xStart = $inner.X
            if ($rowW -lt $inner.Width) {
                switch ($align) {
                    ([PsterminalUiAlignment]::Center) { $xStart = $inner.X + [int][Math]::Floor(($inner.Width - $rowW) / 2.0) }
                    ([PsterminalUiAlignment]::Right) { $xStart = $inner.X + ($inner.Width - $rowW) }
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

