# Block widget with borders, multi-aligned titles, padding, border merging, and shadow

class PstuiBlock : PstuiWidget {
    [System.Collections.Generic.List[hashtable]]$Titles
    [PstuiStyle]$TitleStyle
    [PstuiAlignment]$TitleAlignment
    [PstuiTitlePosition]$TitlePosition
    [PstuiBorders]$Borders
    [PstuiStyle]$BorderStyle
    [PstuiBorderType]$BorderType
    [PstuiPadding]$Padding
    [PstuiMergeStrategy]$MergeStrategy
    [bool]$Unicode
    [bool]$Shadow
    [PstuiStyle]$ShadowStyle

    PstuiBlock() : base() {
        $this.Titles = [System.Collections.Generic.List[hashtable]]::new()
        $this.TitleStyle = [PstuiStyle]::Default()
        $this.TitleAlignment = [PstuiAlignment]::Left
        $this.TitlePosition = [PstuiTitlePosition]::Top
        $this.Borders = [PstuiBorders]::None
        $this.BorderStyle = [PstuiStyle]::Default()
        $this.BorderType = [PstuiBorderType]::Plain
        $this.Padding = [PstuiPadding]::new()
        $this.MergeStrategy = [PstuiMergeStrategy]::Replace
        $this.Unicode = $true
        $this.Shadow = $false
        $this.ShadowStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray)).WithModifier([PstuiModifier]::Dim)
    }

    static [PstuiBlock] Bordered() {
        $b = [PstuiBlock]::new()
        $b.Borders = [PstuiBorders]::All
        return $b
    }

    [void] AddTitle([object]$title, [Nullable[PstuiTitlePosition]]$position, [Nullable[PstuiAlignment]]$alignment) {
        $line = [PstuiLine]::From($title)
        $this.Titles.Add(@{
            Line      = $line
            Position  = $position
            Alignment = $alignment
        })
    }

    [bool] HasBorder([PstuiBorders]$flag) {
        return (([int]$this.Borders -band [int]$flag) -ne 0)
    }

    hidden [bool] HasTitleAt([PstuiTitlePosition]$pos) {
        foreach ($t in $this.Titles) {
            $p = if ($null -ne $t.Position) { [PstuiTitlePosition]$t.Position } else { $this.TitlePosition }
            if ($p -eq $pos) { return $true }
        }
        return $false
    }

    [PstuiRect] Inner([PstuiRect]$area) {
        if ($null -eq $area -or $area.IsEmpty()) { return [PstuiRect]::Zero() }
        $x = $area.X
        $y = $area.Y
        $w = $area.Width
        $h = $area.Height

        if ($this.HasBorder([PstuiBorders]::Left)) { $x = [Math]::Min($x + 1, $area.Right()); $w = [Math]::Max(0, $w - 1) }
        if ($this.HasBorder([PstuiBorders]::Right)) { $w = [Math]::Max(0, $w - 1) }
        if ($this.HasBorder([PstuiBorders]::Top) -or $this.HasTitleAt([PstuiTitlePosition]::Top)) {
            $y = [Math]::Min($y + 1, $area.Bottom()); $h = [Math]::Max(0, $h - 1)
        }
        if ($this.HasBorder([PstuiBorders]::Bottom) -or $this.HasTitleAt([PstuiTitlePosition]::Bottom)) {
            $h = [Math]::Max(0, $h - 1)
        }

        $innerRect = [PstuiRect]::new($x, $y, $w, $h)
        return $innerRect.InnerPadding($this.Padding)
    }

    hidden [void] RenderTitlesForSide([PstuiTitlePosition]$side, [PstuiRect]$area, [PstuiBuffer]$buffer) {
        $rowY = if ($side -eq [PstuiTitlePosition]::Top) { $area.Top() } else { $area.Bottom() - 1 }
        $leftBorder = if ($this.HasBorder([PstuiBorders]::Left)) { 1 } else { 0 }
        $rightBorder = if ($this.HasBorder([PstuiBorders]::Right)) { 1 } else { 0 }
        $titleArea = [PstuiRect]::new(
            $area.Left() + $leftBorder,
            $rowY,
            [Math]::Max(0, $area.Width - $leftBorder - $rightBorder),
            1
        )
        if ($titleArea.IsEmpty()) { return }

        $leftTitles = [System.Collections.Generic.List[PstuiLine]]::new()
        $centerTitles = [System.Collections.Generic.List[PstuiLine]]::new()
        $rightTitles = [System.Collections.Generic.List[PstuiLine]]::new()

        foreach ($t in $this.Titles) {
            $p = if ($null -ne $t.Position) { [PstuiTitlePosition]$t.Position } else { $this.TitlePosition }
            if ($p -ne $side) { continue }
            $line = [PstuiLine]$t.Line
            $align = if ($null -ne $t.Alignment) {
                [PstuiAlignment]$t.Alignment
            }
            elseif ($line.HasAlignment) {
                $line.Alignment
            }
            else {
                $this.TitleAlignment
            }
            switch ($align) {
                ([PstuiAlignment]::Left) { $leftTitles.Add($line) }
                ([PstuiAlignment]::Center) { $centerTitles.Add($line) }
                ([PstuiAlignment]::Right) { $rightTitles.Add($line) }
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

    hidden [PstuiPosition] RenderStyledTitleLine([PstuiLine]$line, [int]$x, [int]$y, [int]$maxW, [PstuiStyle]$baseStyle, [PstuiBuffer]$buffer) {
        $rem = $maxW
        $curX = $x
        foreach ($span in $line.Spans) {
            if ($rem -le 0) { break }
            $st = $baseStyle.Patch($line.Style).Patch($span.Style)
            $endPos = $buffer.SetStringN($curX, $y, $span.Content, $rem, $st)
            $rem -= ($endPos.X - $curX)
            $curX = $endPos.X
        }
        return [PstuiPosition]::new($curX, $y)
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        # Optional drop shadow right & bottom (clipped inside buffer)
        if ($this.Shadow) {
            $rightShadow = [PstuiRect]::new($clipped.Right(), $clipped.Top() + 1, 1, $clipped.Height)
            $bottomShadow = [PstuiRect]::new($clipped.Left() + 1, $clipped.Bottom(), $clipped.Width, 1)
            $buffer.SetStyle($rightShadow, $this.ShadowStyle)
            $buffer.SetStyle($bottomShadow, $this.ShadowStyle)
        }

        $buffer.SetStyle($clipped, $this.Style)

        if ($this.BorderType -ne [PstuiBorderType]::None -and $this.Borders -ne [PstuiBorders]::None) {
            $set = [PstuiSymbols]::GetBorderSet($this.BorderType, $this.Unicode)
            $bStyle = $this.Style.Patch($this.BorderStyle)
            $hasTop = $this.HasBorder([PstuiBorders]::Top)
            $hasBottom = $this.HasBorder([PstuiBorders]::Bottom)
            $hasLeft = $this.HasBorder([PstuiBorders]::Left)
            $hasRight = $this.HasBorder([PstuiBorders]::Right)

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
            $this.RenderTitlesForSide([PstuiTitlePosition]::Top, $clipped, $buffer)
            if ($clipped.Height -gt 1 -or (-not $this.HasTitleAt([PstuiTitlePosition]::Top))) {
                $this.RenderTitlesForSide([PstuiTitlePosition]::Bottom, $clipped, $buffer)
            }
        }
    }
}

