# Multi-column Table widget with TableState, headers, footers, column constraints, and highlights

class PsterminalUiTableCell {
    [PsterminalUiText]$Content
    [PsterminalUiStyle]$Style

    PsterminalUiTableCell([object]$content) {
        $this.Content = [PsterminalUiText]::From($content)
        $this.Style = [PsterminalUiStyle]::Default()
    }

    PsterminalUiTableCell([object]$content, [PsterminalUiStyle]$style) {
        $this.Content = [PsterminalUiText]::From($content)
        $this.Style = if ($null -eq $style) { [PsterminalUiStyle]::Default() } else { $style }
    }
}

class PsterminalUiTableRow {
    [System.Collections.Generic.List[PsterminalUiTableCell]]$Cells
    [int]$Height
    [int]$BottomMargin
    [PsterminalUiStyle]$Style

    PsterminalUiTableRow([object[]]$cells) {
        $this.Cells = [System.Collections.Generic.List[PsterminalUiTableCell]]::new()
        if ($null -ne $cells) {
            foreach ($c in $cells) {
                if ($c -is [PsterminalUiTableCell]) { $this.Cells.Add($c) }
                else { $this.Cells.Add([PsterminalUiTableCell]::new($c)) }
            }
        }
        $this.Height = 1
        $this.BottomMargin = 0
        $this.Style = [PsterminalUiStyle]::Default()
    }

    [int] TotalHeight() {
        return $this.Height + $this.BottomMargin
    }
}

class PsterminalUiTable : PsterminalUiWidget {
    [System.Collections.Generic.List[PsterminalUiTableRow]]$Rows
    [PsterminalUiTableRow]$Header
    [PsterminalUiTableRow]$Footer
    [PsterminalUiConstraint[]]$Widths
    [int]$ColumnSpacing
    [PsterminalUiTableState]$State
    [PsterminalUiBlock]$Block
    [PsterminalUiStyle]$RowHighlightStyle
    [PsterminalUiStyle]$ColumnHighlightStyle
    [PsterminalUiStyle]$CellHighlightStyle
    [string]$HighlightSymbol
    [PsterminalUiHighlightSpacing]$HighlightSpacing
    [bool]$Focused
    [scriptblock]$OnSelect

    PsterminalUiTable() : base() {
        $this.Rows = [System.Collections.Generic.List[PsterminalUiTableRow]]::new()
        $this.Header = $null
        $this.Footer = $null
        $this.Widths = @()
        $this.ColumnSpacing = 1
        $this.State = [PsterminalUiTableState]::new()
        $this.Block = $null
        $this.RowHighlightStyle = [PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Reversed)
        $this.ColumnHighlightStyle = [PsterminalUiStyle]::Default()
        $this.CellHighlightStyle = [PsterminalUiStyle]::Default()
        $this.HighlightSymbol = '> '
        $this.HighlightSpacing = [PsterminalUiHighlightSpacing]::WhenSelected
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

    hidden [PsterminalUiRect[]] ComputeColumnRects([int]$x, [int]$y, [int]$width, [int]$height) {
        $colCount = $this.InferColumnCount()
        if ($colCount -le 0 -or $width -le 0 -or $height -le 0) { return @() }
        $constraints = if ($this.Widths.Length -gt 0) {
            $this.Widths
        }
        else {
            $arr = [PsterminalUiConstraint[]]::new($colCount)
            for ($i = 0; $i -lt $colCount; $i++) { $arr[$i] = [PsterminalUiConstraint]::Fill(1) }
            $arr
        }
        return [PsterminalUiLayout]::Horizontal($constraints).WithSpacing($this.ColumnSpacing).Split([PsterminalUiRect]::new($x, $y, $width, $height))
    }

    hidden [void] RenderRowCells([PsterminalUiTableRow]$row, [PsterminalUiRect[]]$colRects, [int]$rowY, [PsterminalUiStyle]$rowStyle, [PsterminalUiBuffer]$buffer, [bool]$isSelectedRow, [Nullable[int]]$selectedCol) {
        $buffer.SetStyle([PsterminalUiRect]::new($colRects[0].X, $rowY, ($colRects[$colRects.Length - 1].Right() - $colRects[0].X), $row.Height), $rowStyle)
        for ($c = 0; $c -lt $row.Cells.Count -and $c -lt $colRects.Length; $c++) {
            $cellObj = $row.Cells[$c]
            $cRect = [PsterminalUiRect]::new($colRects[$c].X, $rowY, $colRects[$c].Width, $row.Height)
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
                $lr = [PsterminalUiRect]::new($cRect.X, $cRect.Y + $li, $cRect.Width, 1)
                $buffer.RenderTextLine($cellObj.Content.Lines[$li], $lr, $cStyle)
            }
        }
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $this.RenderStateful($area, $buffer, $this.State)
    }

    [void] RenderStateful([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [object]$state) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $st = if ($state -is [PsterminalUiTableState]) { $state } else { $this.State }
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
            ([PsterminalUiHighlightSpacing]::Always) { $true }
            ([PsterminalUiHighlightSpacing]::Never) { $false }
            default { $null -ne $st.SelectedRow }
        }
        $symW = if ($showSpacing) {
            [Math]::Min($tableArea.Width, [PsterminalUiUnicode]::GetDisplayWidth($this.HighlightSymbol))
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

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Rows.Count -eq 0 -or $null -eq $event) { return $false }
        $st = $this.State

        if ($event -is [PsterminalUiKeyEvent] -and $this.Focused) {
            if ($event.Key -eq [PsterminalUiKey]::Up) { $st.SelectPreviousRow($this.Rows.Count); return $true }
            if ($event.Key -eq [PsterminalUiKey]::Down) { $st.SelectNextRow($this.Rows.Count); return $true }
            if ($event.Key -eq [PsterminalUiKey]::Home) { $st.Select(0); return $true }
            if ($event.Key -eq [PsterminalUiKey]::End) { $st.Select($this.Rows.Count - 1); return $true }
            if ($event.Key -eq [PsterminalUiKey]::Left -and $null -ne $st.SelectedColumn) {
                $st.SelectedColumn = [Math]::Max(0, [int]$st.SelectedColumn - 1)
                return $true
            }
            if ($event.Key -eq [PsterminalUiKey]::Right) {
                $cols = [Math]::Max(1, $this.InferColumnCount())
                $curC = if ($null -eq $st.SelectedColumn) { 0 } else { [int]$st.SelectedColumn + 1 }
                $st.SelectedColumn = [Math]::Min($cols - 1, $curC)
                return $true
            }
            if ($event.Key -eq [PsterminalUiKey]::Enter -and $null -ne $st.SelectedRow -and $null -ne $this.OnSelect) {
                & $this.OnSelect $st.SelectedRow $this.Rows[[int]$st.SelectedRow] $this $context
                return $true
            }
        }
        elseif ($event -is [PsterminalUiMouseEvent] -and $this.HitTest($event.X, $event.Y)) {
            if ($event.Action -eq [PsterminalUiMouseAction]::ScrollUp) { $st.SelectPreviousRow($this.Rows.Count); return $true }
            if ($event.Action -eq [PsterminalUiMouseAction]::ScrollDown) { $st.SelectNextRow($this.Rows.Count); return $true }
        }
        return $false
    }
}

