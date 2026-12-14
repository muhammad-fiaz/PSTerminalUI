# Multi-column Table widget with TableState, headers, footers, column constraints, and highlights

class PstuiTableCell {
    [PstuiText]$Content
    [PstuiStyle]$Style

    PstuiTableCell([object]$content) {
        $this.Content = [PstuiText]::From($content)
        $this.Style = [PstuiStyle]::Default()
    }

    PstuiTableCell([object]$content, [PstuiStyle]$style) {
        $this.Content = [PstuiText]::From($content)
        $this.Style = if ($null -eq $style) { [PstuiStyle]::Default() } else { $style }
    }
}

class PstuiTableRow {
    [System.Collections.Generic.List[PstuiTableCell]]$Cells
    [int]$Height
    [int]$BottomMargin
    [PstuiStyle]$Style

    PstuiTableRow([object[]]$cells) {
        $this.Cells = [System.Collections.Generic.List[PstuiTableCell]]::new()
        if ($null -ne $cells) {
            foreach ($c in $cells) {
                if ($c -is [PstuiTableCell]) { $this.Cells.Add($c) }
                else { $this.Cells.Add([PstuiTableCell]::new($c)) }
            }
        }
        $this.Height = 1
        $this.BottomMargin = 0
        $this.Style = [PstuiStyle]::Default()
    }

    [int] TotalHeight() {
        return $this.Height + $this.BottomMargin
    }
}

class PstuiTable : PstuiWidget {
    [System.Collections.Generic.List[PstuiTableRow]]$Rows
    [PstuiTableRow]$Header
    [PstuiTableRow]$Footer
    [PstuiConstraint[]]$Widths
    [int]$ColumnSpacing
    [PstuiTableState]$State
    [PstuiBlock]$Block
    [PstuiStyle]$RowHighlightStyle
    [PstuiStyle]$ColumnHighlightStyle
    [PstuiStyle]$CellHighlightStyle
    [string]$HighlightSymbol
    [PstuiHighlightSpacing]$HighlightSpacing
    [bool]$Focused
    [scriptblock]$OnSelect

    PstuiTable() : base() {
        $this.Rows = [System.Collections.Generic.List[PstuiTableRow]]::new()
        $this.Header = $null
        $this.Footer = $null
        $this.Widths = @()
        $this.ColumnSpacing = 1
        $this.State = [PstuiTableState]::new()
        $this.Block = $null
        $this.RowHighlightStyle = [PstuiStyle]::Default().WithModifier([PstuiModifier]::Reversed)
        $this.ColumnHighlightStyle = [PstuiStyle]::Default()
        $this.CellHighlightStyle = [PstuiStyle]::Default()
        $this.HighlightSymbol = '> '
        $this.HighlightSpacing = [PstuiHighlightSpacing]::WhenSelected
        $this.Focused = $false
        $this.Focusable = $true
        $this.OnSelect = $null
    }

    hidden [int] InferColumnCount() {
        $max = $this.Widths.Length
        if ($null -ne $this.Header -and $this.Header.Cells.Count -gt $max) { $max = $this.Header.Cells.Count }
        if ($null -ne $this.Footer -and $this.Footer.Cells.Count -gt $max) { $max = $this.Footer.Cells.Count }
        foreach ($r in $this.Rows) {
            if ($r.Cells.Count -gt $max) { $max = $r.Cells.Count }
        }
        return $max
    }

    hidden [PstuiRect[]] ComputeColumnRects([int]$x, [int]$y, [int]$width, [int]$height) {
        $colCount = $this.InferColumnCount()
        if ($colCount -le 0 -or $width -le 0 -or $height -le 0) { return @() }
        $constraints = if ($this.Widths.Length -gt 0) {
            $this.Widths
        }
        else {
            $arr = [PstuiConstraint[]]::new($colCount)
            for ($i = 0; $i -lt $colCount; $i++) { $arr[$i] = [PstuiConstraint]::Fill(1) }
            $arr
        }
        return [PstuiLayout]::Horizontal($constraints).WithSpacing($this.ColumnSpacing).Split([PstuiRect]::new($x, $y, $width, $height))
    }

    hidden [void] RenderRowCells([PstuiTableRow]$row, [PstuiRect[]]$colRects, [int]$rowY, [PstuiStyle]$rowStyle, [PstuiBuffer]$buffer, [bool]$isSelectedRow, [Nullable[int]]$selectedCol) {
        $buffer.SetStyle([PstuiRect]::new($colRects[0].X, $rowY, ($colRects[$colRects.Length - 1].Right() - $colRects[0].X), $row.Height), $rowStyle)
        for ($c = 0; $c -lt $row.Cells.Count -and $c -lt $colRects.Length; $c++) {
            $cellObj = $row.Cells[$c]
            $cRect = [PstuiRect]::new($colRects[$c].X, $rowY, $colRects[$c].Width, $row.Height)
            $cStyle = $rowStyle.Patch($cellObj.Style)
            if ($null -ne $selectedCol -and [int]$selectedCol -eq $c) {
                $cStyle = $cStyle.Patch($this.ColumnHighlightStyle)
                if ($isSelectedRow) {
                    $cStyle = $cStyle.Patch($this.CellHighlightStyle)
                }
            }
            $buffer.SetStyle($cRect, $cStyle)
            $maxLines = [Math]::Min($cellObj.Content.Lines.Count, $cRect.Height)
            for ($li = 0; $li -lt $maxLines; $li++) {
                $lr = [PstuiRect]::new($cRect.X, $cRect.Y + $li, $cRect.Width, 1)
                $buffer.RenderTextLine($cellObj.Content.Lines[$li], $lr, $cStyle)
            }
        }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderStateful($area, $buffer, $this.State)
    }

    [void] RenderStateful([PstuiRect]$area, [PstuiBuffer]$buffer, [object]$state) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $st = if ($state -is [PstuiTableState]) { $state } else { $this.State }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $tableArea = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $tableArea = $this.Block.Inner($clipped)
        }
        if ($tableArea.IsEmpty()) { return }

        $showSpacing = switch ($this.HighlightSpacing) {
            ([PstuiHighlightSpacing]::Always) { $true }
            ([PstuiHighlightSpacing]::Never) { $false }
            default { $null -ne $st.SelectedRow }
        }
        $symW = if ($showSpacing) {
            [Math]::Min($tableArea.Width, [PstuiUnicode]::GetDisplayWidth($this.HighlightSymbol))
        }
        else { 0 }

        $headerH = if ($null -ne $this.Header) { $this.Header.TotalHeight() } else { 0 }
        $footerH = if ($null -ne $this.Footer) { $this.Footer.TotalHeight() } else { 0 }

        $colX = $tableArea.X + $symW
        $colW = [Math]::Max(0, $tableArea.Width - $symW)
        $colRects = $this.ComputeColumnRects($colX, $tableArea.Y, $colW, $tableArea.Height)
        if ($colRects.Length -eq 0) { return }

        $curY = $tableArea.Y
        if ($null -ne $this.Header -and ($curY + $this.Header.Height) -le $tableArea.Bottom()) {
            $hStyle = $this.Style.Patch($this.Header.Style)
            $this.RenderRowCells($this.Header, $colRects, $curY, $hStyle, $buffer, $false, $null)
            $curY += $headerH
        }

        $bodyBottom = [Math]::Max($curY, $tableArea.Bottom() - $footerH)
        $bodyHeight = [Math]::Max(0, $bodyBottom - $curY)

        if ($this.Rows.Count -gt 0 -and $bodyHeight -gt 0) {
            if ($null -ne $st.SelectedRow -and $st.SelectedRow -ge $this.Rows.Count) {
                $st.SelectedRow = $this.Rows.Count - 1
            }

            $first = [Math]::Clamp($st.Offset, 0, $this.Rows.Count - 1)
            $last = $first
            $usedH = 0
            for ($i = $first; $i -lt $this.Rows.Count; $i++) {
                $rh = $this.Rows[$i].TotalHeight()
                if ($usedH + $rh -gt $bodyHeight) { break }
                $usedH += $rh
                $last++
            }
            if ($null -ne $st.SelectedRow) {
                $sel = [int]$st.SelectedRow
                while ($sel -ge $last -and $last -lt $this.Rows.Count) {
                    $usedH += $this.Rows[$last].TotalHeight()
                    $last++
                    while ($usedH -gt $bodyHeight -and $first -lt $last) {
                        $usedH -= $this.Rows[$first].TotalHeight()
                        $first++
                    }
                }
                while ($sel -lt $first -and $first -gt 0) {
                    $first--
                    $usedH += $this.Rows[$first].TotalHeight()
                    while ($usedH -gt $bodyHeight -and $last -gt $first) {
                        $last--
                        $usedH -= $this.Rows[$last].TotalHeight()
                    }
                }
            }
            $st.Offset = $first

            $ry = $curY
            for ($i = $first; $i -lt $last; $i++) {
                $row = $this.Rows[$i]
                $isSel = ($null -ne $st.SelectedRow -and [int]$st.SelectedRow -eq $i)
                $rStyle = $this.Style.Patch($row.Style)
                if ($isSel) { $rStyle = $rStyle.Patch($this.RowHighlightStyle) }

                if ($showSpacing -and $symW -gt 0) {
                    $sym = if ($isSel) { $this.HighlightSymbol } else { (' ' * $symW) }
                    $null = $buffer.SetStringN($tableArea.X, $ry, $sym, $symW, $rStyle)
                }
                $this.RenderRowCells($row, $colRects, $ry, $rStyle, $buffer, $isSel, $st.SelectedColumn)
                $ry += $row.TotalHeight()
            }
        }

        if ($null -ne $this.Footer -and $footerH -gt 0 -and ($tableArea.Bottom() - $footerH) -ge $curY) {
            $fy = $tableArea.Bottom() - $footerH
            $fStyle = $this.Style.Patch($this.Footer.Style)
            $this.RenderRowCells($this.Footer, $colRects, $fy, $fStyle, $buffer, $false, $null)
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Rows.Count -eq 0 -or $null -eq $event) { return $false }
        $st = $this.State

        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            if ($event.Key -eq [PstuiKey]::Up) { $st.SelectPreviousRow($this.Rows.Count); return $true }
            if ($event.Key -eq [PstuiKey]::Down) { $st.SelectNextRow($this.Rows.Count); return $true }
            if ($event.Key -eq [PstuiKey]::Home) { $st.Select(0); return $true }
            if ($event.Key -eq [PstuiKey]::End) { $st.Select($this.Rows.Count - 1); return $true }
            if ($event.Key -eq [PstuiKey]::Left -and $null -ne $st.SelectedColumn) {
                $st.SelectedColumn = [Math]::Max(0, [int]$st.SelectedColumn - 1)
                return $true
            }
            if ($event.Key -eq [PstuiKey]::Right) {
                $cols = [Math]::Max(1, $this.InferColumnCount())
                $curC = if ($null -eq $st.SelectedColumn) { 0 } else { [int]$st.SelectedColumn + 1 }
                $st.SelectedColumn = [Math]::Min($cols - 1, $curC)
                return $true
            }
            if ($event.Key -eq [PstuiKey]::Enter -and $null -ne $st.SelectedRow -and $null -ne $this.OnSelect) {
                & $this.OnSelect $st.SelectedRow $this.Rows[[int]$st.SelectedRow] $this $context
                return $true
            }
        }
        elseif ($event -is [PstuiMouseEvent] -and $this.HitTest($event.X, $event.Y)) {
            if ($event.Action -eq [PstuiMouseAction]::ScrollUp) { $st.SelectPreviousRow($this.Rows.Count); return $true }
            if ($event.Action -eq [PstuiMouseAction]::ScrollDown) { $st.SelectNextRow($this.Rows.Count); return $true }
        }
        return $false
    }
}

