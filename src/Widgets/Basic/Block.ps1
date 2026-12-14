# Block widget with borders, multi-aligned titles, padding, border merging, and shadow

class PsterminalUiBlock : PsterminalUiWidget {
    [System.Collections.Generic.List[hashtable]]$Titles
    [PsterminalUiStyle]$TitleStyle
    [PsterminalUiAlignment]$TitleAlignment
    [PsterminalUiTitlePosition]$TitlePosition
    [PsterminalUiBorders]$Borders
    [PsterminalUiStyle]$BorderStyle
    [PsterminalUiBorderType]$BorderType
    [PsterminalUiPadding]$Padding
    [PsterminalUiMergeStrategy]$MergeStrategy
    [bool]$Unicode
    [bool]$Shadow
    [PsterminalUiStyle]$ShadowStyle

    PsterminalUiBlock() : base() {
        $this.Titles = [System.Collections.Generic.List[hashtable]]::new()
        $this.TitleStyle = [PsterminalUiStyle]::Default()
        $this.TitleAlignment = [PsterminalUiAlignment]::Left
        $this.TitlePosition = [PsterminalUiTitlePosition]::Top
        $this.Borders = [PsterminalUiBorders]::None
        $this.BorderStyle = [PsterminalUiStyle]::Default()
        $this.BorderType = [PsterminalUiBorderType]::Plain
        $this.Padding = [PsterminalUiPadding]::new()
        $this.MergeStrategy = [PsterminalUiMergeStrategy]::Replace
        $this.Unicode = $true
        $this.Shadow = $false
        $this.ShadowStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray)).WithModifier([PsterminalUiModifier]::Dim)
    }

    static [PsterminalUiBlock] Bordered() {
        $b = [PsterminalUiBlock]::new()
        $b.Borders = [PsterminalUiBorders]::All
        return $b
    }

    [void] AddTitle([object]$title, [Nullable[PsterminalUiTitlePosition]]$position, [Nullable[PsterminalUiAlignment]]$alignment) {
        $line = [PsterminalUiLine]::From($title)
        $this.Titles.Add(@{
            Line      = $line
            Position  = $position
            Alignment = $alignment
        })
    }

    [bool] HasBorder([PsterminalUiBorders]$flag) {
        return (([int]$this.Borders -band [int]$flag) -ne 0)
    }

    hidden [bool] HasTitleAt([PsterminalUiTitlePosition]$pos) {
        foreach ($t in $this.Titles) {
            $p = if ($null -ne $t.Position) { [PsterminalUiTitlePosition]$t.Position } else { $this.TitlePosition }
            if ($p -eq $pos) { return $true }
        }
        return $false
    }

    [PsterminalUiRect] Inner([PsterminalUiRect]$area) {
        if ($null -eq $area -or $area.IsEmpty()) { return [PsterminalUiRect]::Zero() }
        $x = $area.X
        $y = $area.Y
        $w = $area.Width
        $h = $area.Height

        if ($this.HasBorder([PsterminalUiBorders]::Left)) { $x = [Math]::Min($x + 1, $area.Right()); $w = [Math]::Max(0, $w - 1) }
        if ($this.HasBorder([PsterminalUiBorders]::Right)) { $w = [Math]::Max(0, $w - 1) }
        if ($this.HasBorder([PsterminalUiBorders]::Top) -or $this.HasTitleAt([PsterminalUiTitlePosition]::Top)) {
            $y = [Math]::Min($y + 1, $area.Bottom()); $h = [Math]::Max(0, $h - 1)
        }
        if ($this.HasBorder([PsterminalUiBorders]::Bottom) -or $this.HasTitleAt([PsterminalUiTitlePosition]::Bottom)) {
            $h = [Math]::Max(0, $h - 1)
        }

        $innerRect = [PsterminalUiRect]::new($x, $y, $w, $h)
        return $innerRect.InnerPadding($this.Padding)
    }

    hidden [void] RenderTitlesForSide([PsterminalUiTitlePosition]$side, [PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $rowY = if ($side -eq [PsterminalUiTitlePosition]::Top) { $area.Top() } else { $area.Bottom() - 1 }
        $leftBorder = if ($this.HasBorder([PsterminalUiBorders]::Left)) { 1 } else { 0 }
        $rightBorder = if ($this.HasBorder([PsterminalUiBorders]::Right)) { 1 } else { 0 }
        $titleArea = [PsterminalUiRect]::new(
            $area.Left() + $leftBorder,
            $rowY,
            [Math]::Max(0, $area.Width - $leftBorder - $rightBorder),
            1
        )
        if ($titleArea.IsEmpty()) { return }

        $leftTitles = [System.Collections.Generic.List[PsterminalUiLine]]::new()
        $centerTitles = [System.Collections.Generic.List[PsterminalUiLine]]::new()
        $rightTitles = [System.Collections.Generic.List[PsterminalUiLine]]::new()

        foreach ($t in $this.Titles) {
            $p = if ($null -ne $t.Position) { [PsterminalUiTitlePosition]$t.Position } else { $this.TitlePosition }
            if ($p -ne $side) { continue }
            $line = [PsterminalUiLine]$t.Line
            $align = if ($null -ne $t.Alignment) {
                [PsterminalUiAlignment]$t.Alignment
            }
            elseif ($line.HasAlignment) {
                $line.Alignment
            }
            else {
                $this.TitleAlignment
            }
            switch ($align) {
                ([PsterminalUiAlignment]::Left) { $leftTitles.Add($line) }
                ([PsterminalUiAlignment]::Center) { $centerTitles.Add($line) }
                ([PsterminalUiAlignment]::Right) { $rightTitles.Add($line) }
            }
        }

        $baseTitleStyle = $this.Style.Patch($this.TitleStyle)

        # Render centered title first (so left/right or center share space cleanly)
        $totalCenterW = 0
        for ($i = 0; $i -lt $centerTitles.Count; $i++) {
            $totalCenterW += $centerTitles[$i].Width()
            if ($i -gt 0) { $totalCenterW += 1 }
        }
        if ($totalCenterW -gt 0) {
            $startC = $titleArea.X + [Math]::Max(0, [int][Math]::Floor(($titleArea.Width - $totalCenterW) / 2.0))
            $curX = $startC
            for ($i = 0; $i -lt $centerTitles.Count; $i++) {
                $rem = $titleArea.Right() - $curX
                if ($rem -le 0) { break }
                $endP = $this.RenderStyledTitleLine($centerTitles[$i], $curX, $rowY, $rem, $baseTitleStyle, $buffer)
                $curX = $endP.X + 1
            }
        }

        # Render left-aligned titles
        $curLeft = $titleArea.X
        for ($i = 0; $i -lt $leftTitles.Count; $i++) {
            $rem = $titleArea.Right() - $curLeft
            if ($rem -le 0) { break }
            $endP = $this.RenderStyledTitleLine($leftTitles[$i], $curLeft, $rowY, $rem, $baseTitleStyle, $buffer)
            $curLeft = $endP.X + 1
        }

        # Render right-aligned titles right-to-left
        $curRight = $titleArea.Right()
        for ($i = $rightTitles.Count - 1; $i -ge 0; $i--) {
            $tl = $rightTitles[$i]
            $tw = [Math]::Min($tl.Width(), $curRight - $titleArea.X)
            if ($tw -le 0) { break }
            $sx = $curRight - $tw
            $null = $this.RenderStyledTitleLine($tl, $sx, $rowY, $tw, $baseTitleStyle, $buffer)
            $curRight = $sx - 1
        }
    }

    hidden [PsterminalUiPosition] RenderStyledTitleLine([PsterminalUiLine]$line, [int]$x, [int]$y, [int]$maxW, [PsterminalUiStyle]$baseStyle, [PsterminalUiBuffer]$buffer) {
        $rem = $maxW
        $curX = $x
        foreach ($span in $line.Spans) {
            if ($rem -le 0) { break }
            $st = $baseStyle.Patch($line.Style).Patch($span.Style)
            $endPos = $buffer.SetStringN($curX, $y, $span.Content, $rem, $st)
            $rem -= ($endPos.X - $curX)
            $curX = $endPos.X
        }
        return [PsterminalUiPosition]::new($curX, $y)
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        # Optional drop shadow right & bottom (clipped inside buffer)
        if ($this.Shadow) {
            $rightShadow = [PsterminalUiRect]::new($clipped.Right(), $clipped.Top() + 1, 1, $clipped.Height)
            $bottomShadow = [PsterminalUiRect]::new($clipped.Left() + 1, $clipped.Bottom(), $clipped.Width, 1)
            $buffer.SetStyle($rightShadow, $this.ShadowStyle)
            $buffer.SetStyle($bottomShadow, $this.ShadowStyle)
        }

        $buffer.SetStyle($clipped, $this.Style)

        if ($this.BorderType -ne [PsterminalUiBorderType]::None -and $this.Borders -ne [PsterminalUiBorders]::None) {
            $set = [PsterminalUiSymbols]::GetBorderSet($this.BorderType, $this.Unicode)
            $bStyle = $this.Style.Patch($this.BorderStyle)
            $hasTop = $this.HasBorder([PsterminalUiBorders]::Top)
            $hasBottom = $this.HasBorder([PsterminalUiBorders]::Bottom)
            $hasLeft = $this.HasBorder([PsterminalUiBorders]::Left)
            $hasRight = $this.HasBorder([PsterminalUiBorders]::Right)

            $left = $clipped.Left()
            $right = $clipped.Right() - 1
            $top = $clipped.Top()
            $bottom = $clipped.Bottom() - 1

            $putBorderCell = {
                param([int]$bx, [int]$by, [string]$sym)
                $cell = $buffer.TryGetCell($bx, $by)
                if ($null -ne $cell) {
                    $null = $cell.MergeSymbol($sym, $this.MergeStrategy).SetStyle($bStyle)
                }
            }

            if ($hasLeft) {
                for ($y = $top; $y -le $bottom; $y++) { & $putBorderCell $left $y $set.VerticalLeft }
            }
            if ($hasRight) {
                for ($y = $top; $y -le $bottom; $y++) { & $putBorderCell $right $y $set.VerticalRight }
            }
            if ($hasTop) {
                for ($x = $left; $x -le $right; $x++) { & $putBorderCell $x $top $set.HorizontalTop }
            }
            if ($hasBottom) {
                for ($x = $left; $x -le $right; $x++) { & $putBorderCell $x $bottom $set.HorizontalBottom }
            }

            if ($hasTop -and $hasLeft) { & $putBorderCell $left $top $set.TopLeft }
            if ($hasTop -and $hasRight) { & $putBorderCell $right $top $set.TopRight }
            if ($hasBottom -and $hasLeft) { & $putBorderCell $left $bottom $set.BottomLeft }
            if ($hasBottom -and $hasRight) { & $putBorderCell $right $bottom $set.BottomRight }
        }

        if ($this.Titles.Count -gt 0) {
            $this.RenderTitlesForSide([PsterminalUiTitlePosition]::Top, $clipped, $buffer)
            if ($clipped.Height -gt 1 -or (-not $this.HasTitleAt([PsterminalUiTitlePosition]::Top))) {
                $this.RenderTitlesForSide([PsterminalUiTitlePosition]::Bottom, $clipped, $buffer)
            }
        }
    }
}

