# Two-dimensional cell buffer and differential comparison engine

class PsterminalUiDiffUpdate {
    [int]$X
    [int]$Y
    [PsterminalUiCell]$Cell

    PsterminalUiDiffUpdate([int]$x, [int]$y, [PsterminalUiCell]$cell) {
        $this.X = $x
        $this.Y = $y
        $this.Cell = $cell
    }
}

class PsterminalUiBuffer {
    [PsterminalUiRect]$Area
    [PsterminalUiCell[]]$Cells

    hidden static [int]$VisibleOnBlankMask = (
        [int][PsterminalUiModifier]::Reversed -bor
        [int][PsterminalUiModifier]::Underlined -bor
        [int][PsterminalUiModifier]::SlowBlink -bor
        [int][PsterminalUiModifier]::RapidBlink -bor
        [int][PsterminalUiModifier]::CrossedOut -bor
        [int][PsterminalUiModifier]::DoubleUnderlined -bor
        [int][PsterminalUiModifier]::UnderCurled -bor
        [int][PsterminalUiModifier]::UnderDotted -bor
        [int][PsterminalUiModifier]::UnderDashed
    )

    PsterminalUiBuffer() {
        $this.Area = [PsterminalUiRect]::Zero()
        $this.Cells = [PsterminalUiCell[]]::new(0)
    }

    PsterminalUiBuffer([PsterminalUiRect]$area) {
        $this.Area = if ($null -eq $area) { [PsterminalUiRect]::Zero() } else { $area }
        $len = [int]$this.Area.Area()
        $arr = [PsterminalUiCell[]]::new($len)
        for ($i = 0; $i -lt $len; $i++) {
            $arr[$i] = [PsterminalUiCell]::new()
        }
        $this.Cells = $arr
    }

    static [PsterminalUiBuffer] Empty([PsterminalUiRect]$area) {
        return [PsterminalUiBuffer]::new($area)
    }

    static [PsterminalUiBuffer] Filled([PsterminalUiRect]$area, [PsterminalUiCell]$template) {
        $buf = [PsterminalUiBuffer]::new($area)
        if ($null -ne $template) {
            for ($i = 0; $i -lt $buf.Cells.Length; $i++) {
                $buf.Cells[$i].CopyFrom($template)
            }
        }
        return $buf
    }

    static [PsterminalUiBuffer] WithLines([string[]]$lines) {
        if ($null -eq $lines -or $lines.Length -eq 0) {
            return [PsterminalUiBuffer]::Empty([PsterminalUiRect]::Zero())
        }
        $maxW = 0
        foreach ($l in $lines) {
            $w = [PsterminalUiUnicode]::GetDisplayWidth($l)
            if ($w -gt $maxW) { $maxW = $w }
        }
        $buf = [PsterminalUiBuffer]::Empty([PsterminalUiRect]::new(0, 0, $maxW, $lines.Length))
        $style = [PsterminalUiStyle]::Default()
        for ($y = 0; $y -lt $lines.Length; $y++) {
            $null = $buf.SetStringN(0, $y, $lines[$y], $maxW, $style)
        }
        return $buf
    }

    [int] IndexOfOpt([int]$x, [int]$y) {
        if (-not $this.Area.Contains($x, $y)) { return -1 }
        return ($y - $this.Area.Y) * $this.Area.Width + ($x - $this.Area.X)
    }

    [PsterminalUiCell] TryGetCell([int]$x, [int]$y) {
        $idx = $this.IndexOfOpt($x, $y)
        if ($idx -lt 0 -or $idx -ge $this.Cells.Length) { return $null }
        return $this.Cells[$idx]
    }

    [PsterminalUiCell] GetCell([int]$x, [int]$y) {
        $idx = $this.IndexOfOpt($x, $y)
        if ($idx -lt 0) {
            throw [System.ArgumentOutOfRangeException]::new("Position ($x, $y) is outside buffer area $($this.Area).")
        }
        return $this.Cells[$idx]
    }

    [void] Reset() {
        $cellBuf = $this.Cells
        for ($i = 0; $i -lt $cellBuf.Length; $i++) {
            $cellBuf[$i].Reset()
        }
    }

    [void] Resize([PsterminalUiRect]$newArea) {
        if ($null -eq $newArea) { $newArea = [PsterminalUiRect]::Zero() }
        $newLen = [int]$newArea.Area()
        if ($this.Cells.Length -ne $newLen) {
            $oldLen = $this.Cells.Length
            $arr = [PsterminalUiCell[]]::new($newLen)
            $copyLen = [Math]::Min($oldLen, $newLen)
            for ($i = 0; $i -lt $copyLen; $i++) {
                $arr[$i] = $this.Cells[$i]
            }
            for ($i = $copyLen; $i -lt $newLen; $i++) {
                $arr[$i] = [PsterminalUiCell]::new()
            }
            $this.Cells = $arr
        }
        $this.Area = $newArea
    }

    [void] SetStyle([PsterminalUiRect]$area, [PsterminalUiStyle]$style) {
        if ($null -eq $area -or $null -eq $style) { return }
        $clipped = $this.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }
        $w = $this.Area.Width
        $ax = $this.Area.X
        $ay = $this.Area.Y
        $cellBuf = $this.Cells

        for ($y = $clipped.Top(); $y -lt $clipped.Bottom(); $y++) {
            $rowOffset = ($y - $ay) * $w - $ax
            for ($x = $clipped.Left(); $x -lt $clipped.Right(); $x++) {
                $null = $cellBuf[$rowOffset + $x].SetStyle($style)
            }
        }
    }

    [void] SetString([int]$x, [int]$y, [string]$text, [PsterminalUiStyle]$style) {
        $null = $this.SetStringN($x, $y, $text, [int]::MaxValue, $style)
    }

    [PsterminalUiPosition] SetStringN([int]$x, [int]$y, [string]$text, [int]$maxWidth, [PsterminalUiStyle]$style) {
        if ([string]::IsNullOrEmpty($text) -or $maxWidth -le 0 -or (-not $this.Area.Contains($x, $y))) {
            return [PsterminalUiPosition]::new($x, $y)
        }

        $remaining = [Math]::Min($this.Area.Right() - $x, $maxWidth)
        if ($remaining -le 0) {
            return [PsterminalUiPosition]::new($x, $y)
        }

        $cellBuf = $this.Cells
        $rowBase = ($y - $this.Area.Y) * $this.Area.Width + ($x - $this.Area.X)

        if ([PsterminalUiUnicode]::IsAsciiPrintable($text)) {
            $writeLen = [Math]::Min($text.Length, $remaining)
            for ($i = 0; $i -lt $writeLen; $i++) {
                $cell = $cellBuf[$rowBase + $i]
                $null = $cell.SetChar($text[$i])
                if ($null -ne $style) { $null = $cell.SetStyle($style) }
            }
            return [PsterminalUiPosition]::new($x + $writeLen, $y)
        }

        $curX = $x
        $enum = [System.Globalization.StringInfo]::GetTextElementEnumerator($text)
        while ($enum.MoveNext()) {
            $g = $enum.GetTextElement()
            if ([PsterminalUiUnicode]::ContainsControl($g)) { continue }
            $gw = [PsterminalUiUnicode]::GetGraphemeWidth($g)
            if ($gw -le 0) {
                # Append combining mark to previous cell on this row if already written
                if ($curX -gt $x) {
                    $prevCell = $this.TryGetCell($curX - 1, $y)
                    if ($null -ne $prevCell) { $null = $prevCell.AppendSymbol($g) }
                }
                continue
            }
            if ($gw -gt $remaining) { break }

            $idx = $this.IndexOfOpt($curX, $y)
            if ($idx -lt 0) { break }
            $null = $cellBuf[$idx].SetSymbol($g)
            if ($null -ne $style) { $null = $cellBuf[$idx].SetStyle($style) }

            # Reset trailing cells covered by multi-width grapheme
            for ($k = 1; $k -lt $gw; $k++) {
                $tIdx = $this.IndexOfOpt($curX + $k, $y)
                if ($tIdx -ge 0) { $cellBuf[$tIdx].Reset() }
            }

            $curX += $gw
            $remaining -= $gw
        }
        return [PsterminalUiPosition]::new($curX, $y)
    }

    [PsterminalUiPosition] SetSpan([int]$x, [int]$y, [PsterminalUiSpan]$span, [int]$maxWidth) {
        if ($null -eq $span) { return [PsterminalUiPosition]::new($x, $y) }
        return $this.SetStringN($x, $y, $span.Content, $maxWidth, $span.Style)
    }

    [PsterminalUiPosition] SetLine([int]$x, [int]$y, [PsterminalUiLine]$line, [int]$maxWidth) {
        if ($null -eq $line -or $maxWidth -le 0) { return [PsterminalUiPosition]::new($x, $y) }
        $remaining = $maxWidth
        $curX = $x
        foreach ($span in $line.Spans) {
            if ($remaining -le 0) { break }
            $mergedStyle = $line.Style.Patch($span.Style)
            $endPos = $this.SetStringN($curX, $y, $span.Content, $remaining, $mergedStyle)
            $written = $endPos.X - $curX
            $curX = $endPos.X
            $remaining = [Math]::Max(0, $remaining - $written)
        }
        return [PsterminalUiPosition]::new($curX, $y)
    }

    [void] RenderTextLine([PsterminalUiLine]$line, [PsterminalUiRect]$area, [PsterminalUiStyle]$baseStyle) {
        if ($null -eq $line -or $null -eq $area) { return }
        $clipped = $this.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }

        $lineStyle = if ($null -ne $baseStyle) { $baseStyle.Patch($line.Style) } else { $line.Style }
        $rowRect = [PsterminalUiRect]::new($clipped.X, $clipped.Y, $clipped.Width, 1)
        $this.SetStyle($rowRect, $lineStyle)

        $lineW = $line.Width()
        $align = if ($line.HasAlignment) { $line.Alignment } else { [PsterminalUiAlignment]::Left }
        $startX = $clipped.X
        if ($lineW -lt $clipped.Width) {
            switch ($align) {
                ([PsterminalUiAlignment]::Center) { $startX = $clipped.X + [int][Math]::Floor(($clipped.Width - $lineW) / 2.0) }
                ([PsterminalUiAlignment]::Right) { $startX = $clipped.X + ($clipped.Width - $lineW) }
            }
        }

        $remaining = $clipped.Right() - $startX
        $curX = $startX
        foreach ($span in $line.Spans) {
            if ($remaining -le 0) { break }
            $sStyle = $lineStyle.Patch($span.Style)
            $endPos = $this.SetStringN($curX, $clipped.Y, $span.Content, $remaining, $sStyle)
            $written = $endPos.X - $curX
            $curX = $endPos.X
            $remaining = [Math]::Max(0, $remaining - $written)
        }
    }

    [void] Merge([PsterminalUiBuffer]$other) {
        if ($null -eq $other) { return }
        $union = $this.Area.Union($other.Area)
        $newLen = [int]$union.Area()
        $newCells = [PsterminalUiCell[]]::new($newLen)
        for ($i = 0; $i -lt $newLen; $i++) {
            $newCells[$i] = [PsterminalUiCell]::new()
        }

        for ($y = $this.Area.Top(); $y -lt $this.Area.Bottom(); $y++) {
            for ($x = $this.Area.Left(); $x -lt $this.Area.Right(); $x++) {
                $oldIdx = $this.IndexOfOpt($x, $y)
                $newIdx = ($y - $union.Y) * $union.Width + ($x - $union.X)
                $newCells[$newIdx].CopyFrom($this.Cells[$oldIdx])
            }
        }
        for ($y = $other.Area.Top(); $y -lt $other.Area.Bottom(); $y++) {
            for ($x = $other.Area.Left(); $x -lt $other.Area.Right(); $x++) {
                $oIdx = $other.IndexOfOpt($x, $y)
                $newIdx = ($y - $union.Y) * $union.Width + ($x - $union.X)
                $newCells[$newIdx].CopyFrom($other.Cells[$oIdx])
            }
        }
        $this.Area = $union
        $this.Cells = $newCells
    }

    hidden static [bool] IsStyleVisibleOnBlank([PsterminalUiCell]$cell) {
        if (-not $cell.Bg.Equals([PsterminalUiColor]::Reset())) { return $true }
        return (([int]$cell.Modifier -band [PsterminalUiBuffer]::VisibleOnBlankMask) -ne 0)
    }

    [System.Collections.Generic.List[PsterminalUiDiffUpdate]] Diff([PsterminalUiBuffer]$nextBuffer) {
        if ($null -eq $nextBuffer) {
            throw [System.ArgumentNullException]::new('nextBuffer')
        }
        if ($this.Area.X -ne $nextBuffer.Area.X -or
            $this.Area.Y -ne $nextBuffer.Area.Y -or
            $this.Area.Width -ne $nextBuffer.Area.Width) {
            throw [System.InvalidOperationException]::new(
                "Buffer areas must have identical X, Y, and Width for diffing: prev=$($this.Area), next=$($nextBuffer.Area)."
            )
        }

        $updates = [System.Collections.Generic.List[PsterminalUiDiffUpdate]]::new()
        $w = $this.Area.Width
        $h = [Math]::Min($this.Area.Height, $nextBuffer.Area.Height)
        $len = $w * $h
        if ($len -le 0) { return $updates }

        $prev = $this.Cells
        $next = $nextBuffer.Cells
        $ax = $this.Area.X
        $ay = $this.Area.Y
        $emptyCell = [PsterminalUiCell]::new()

        $skipOpt = [PsterminalUiCellDiffOption]::Skip
        $noneOpt = [PsterminalUiCellDiffOption]::None
        $forcedOpt = [PsterminalUiCellDiffOption]::ForcedWidth

        # State indices: [0]=covered, [1]=forcedCovered, [2]=prevGlyph
        $diffState = [int[]]@(0, 0, 0)

        $i = 0
        while ($i -lt $len) {
            $current = $next[$i]
            if ($current.DiffOption -eq $skipOpt) {
                $i++
                continue
            }

            $previous = if ($i -lt $diffState[0]) { $emptyCell } else { $prev[$i] }

            if ($current.DiffOption -eq $forcedOpt) {
                $fw = [Math]::Max(1, $current.ForcedWidth)
                if ($i -lt $diffState[1] -or (-not $current.EqualsCell($previous))) {
                    [PsterminalUiBuffer]::MarkOverwritten($i, $fw, $w, $len, $prev, $next, $diffState)
                    $cx = ($i % $w) + $ax
                    $cy = [int][Math]::Floor($i / $w) + $ay
                    $updates.Add([PsterminalUiDiffUpdate]::new($cx, $cy, $current))
                }
                $i += $fw
                continue
            }

            $cw = if ($current.CachedWidth -ge 1) { $current.CachedWidth } else { [Math]::Max(1, $current.CellWidth()) }
            if ($current.DiffOption -eq $noneOpt -and
                $i -ge $diffState[1] -and
                $current.EqualsCell($previous)) {
                $i += $cw
                continue
            }

            $pw = [Math]::Max(1, $previous.CellWidth())
            $prevVisibleOnBlank = [PsterminalUiBuffer]::IsStyleVisibleOnBlank($previous)
            $uncertain = ($cw -gt 1) -and [PsterminalUiUnicode]::HasUncertainWidth($current.Symbol)

            # Handle stale blank-visible trailing cells or VS16 uncertain-width glyphs by clearing trailing columns before/around leading cell.
            $sameSymbolDiffStyle = ($cw -gt 1) -and ($current.Symbol -ceq $previous.Symbol) -and (-not $current.GetStyle().Equals($previous.GetStyle())) -and $prevVisibleOnBlank

            if ($sameSymbolDiffStyle -or $uncertain) {
                $tEnd = [Math]::Min($len, $i + $cw)
                $t = $i + 1
                while ($t -lt $tEnd) {
                    $tc = $next[$t]
                    $tw = [Math]::Max(1, $tc.CellWidth())
                    $prevSym = if ($t -lt $diffState[0]) { ' ' } else { $prev[$t].Symbol }
                    if ($tc.DiffOption -ne [PsterminalUiCellDiffOption]::Skip -and ($sameSymbolDiffStyle -or $t -lt $diffState[1] -or $prevSym -cne $tc.Symbol)) {
                        [PsterminalUiBuffer]::MarkOverwritten($t, $tw, $w, $len, $prev, $next, $diffState)
                        $tx = ($t % $w) + $ax
                        $ty = [int][Math]::Floor($t / $w) + $ay
                        $updates.Add([PsterminalUiDiffUpdate]::new($tx, $ty, $tc))
                    }
                    $t += $tw
                }
                [PsterminalUiBuffer]::MarkOverwritten($i, $cw, $w, $len, $prev, $next, $diffState)
                $cx = ($i % $w) + $ax
                $cy = [int][Math]::Floor($i / $w) + $ay
                $updates.Add([PsterminalUiDiffUpdate]::new($cx, $cy, $current))
                $i = $tEnd
                continue
            }

            [PsterminalUiBuffer]::MarkOverwritten($i, $cw, $w, $len, $prev, $next, $diffState)
            $cx = ($i % $w) + $ax
            $cy = [int][Math]::Floor($i / $w) + $ay
            $updates.Add([PsterminalUiDiffUpdate]::new($cx, $cy, $current))

            if ($cw -eq 1 -and $pw -gt 1 -and $prevVisibleOnBlank) {
                $tEnd = [Math]::Min($len, $i + $pw)
                $t = $i + 1
                while ($t -lt $tEnd) {
                    $tc = $next[$t]
                    $tw = [Math]::Max(1, $tc.CellWidth())
                    if ($tc.DiffOption -ne [PsterminalUiCellDiffOption]::Skip) {
                        [PsterminalUiBuffer]::MarkOverwritten($t, $tw, $w, $len, $prev, $next, $diffState)
                        $tx = ($t % $w) + $ax
                        $ty = [int][Math]::Floor($t / $w) + $ay
                        $updates.Add([PsterminalUiDiffUpdate]::new($tx, $ty, $tc))
                    }
                    $t += $tw
                }
                $i = $tEnd
                continue
            }

            $i += $cw
        }

        return $updates
    }

    static hidden [void] MarkOverwritten(
        [int]$start,
        [int]$width,
        [int]$bufWidth,
        [int]$len,
        [PsterminalUiCell[]]$prev,
        [PsterminalUiCell[]]$next,
        [int[]]$diffState
    ) {
        $end = [Math]::Min($start + $width, $len)
        $nextVisible = [PsterminalUiBuffer]::IsStyleVisibleOnBlank($next[$start])

        while ($diffState[2] -lt $end) {
            $k = $diffState[2]
            $pCell = $prev[$k]
            if ($pCell.DiffOption -eq [PsterminalUiCellDiffOption]::Skip) {
                $diffState[2] = $k + 1
                continue
            }
            $rowEnd = ([int][Math]::Floor($k / $bufWidth) + 1) * $bufWidth
            $pW = [Math]::Max(1, $pCell.CellWidth())
            $oldEnd = [Math]::Min($len, [Math]::Min($rowEnd, $k + $pW))
            $diffState[2] = $oldEnd
            if ($k -ge $start -and $oldEnd -gt $end) {
                if ($oldEnd -gt $diffState[0]) { $diffState[0] = $oldEnd }
                if ($nextVisible -or [PsterminalUiBuffer]::IsStyleVisibleOnBlank($pCell)) {
                    if ($oldEnd -gt $diffState[1]) { $diffState[1] = $oldEnd }
                }
            }
        }
    }

    [string[]] ExportLines() {
        if ($this.Area.IsEmpty()) { return @() }
        $w = $this.Area.Width
        $h = $this.Area.Height
        $lines = [string[]]::new($h)
        $sb = [System.Text.StringBuilder]::new($w)

        for ($y = 0; $y -lt $h; $y++) {
            $null = $sb.Clear()
            $skip = 0
            $rowOffset = $y * $w
            for ($x = 0; $x -lt $w; $x++) {
                $cell = $this.Cells[$rowOffset + $x]
                if ($skip -eq 0) {
                    $null = $sb.Append($cell.Symbol)
                }
                $skip = [Math]::Max(0, [Math]::Max($skip, $cell.CellWidth()) - 1)
            }
            $lines[$y] = $sb.ToString()
        }
        return $lines
    }

    [string] ToString() {
        return ($this.ExportLines() -join "`n")
    }
}

