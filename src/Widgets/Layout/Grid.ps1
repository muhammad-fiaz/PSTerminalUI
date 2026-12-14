# 2D Grid layout widget supporting row/column constraints, gaps, and cell spanning

class PstuiGridItem {
    [object]$Widget
    [int]$Row
    [int]$Column
    [int]$RowSpan
    [int]$ColumnSpan

    PstuiGridItem([object]$widget, [int]$row, [int]$column, [int]$rowSpan, [int]$colSpan) {
        $this.Widget = $widget
        $this.Row = [Math]::Max(0, $row)
        $this.Column = [Math]::Max(0, $column)
        $this.RowSpan = [Math]::Max(1, $rowSpan)
        $this.ColumnSpan = [Math]::Max(1, $colSpan)
    }
}

class PstuiGrid : PstuiWidget {
    [PstuiConstraint[]]$Rows
    [PstuiConstraint[]]$Columns
    [int]$RowGap
    [int]$ColumnGap
    [PstuiMargin]$Margin
    [PstuiBlock]$Block
    [System.Collections.Generic.List[PstuiGridItem]]$Items

    PstuiGrid() : base() {
        $this.Rows = @([PstuiConstraint]::Fill(1))
        $this.Columns = @([PstuiConstraint]::Fill(1))
        $this.RowGap = 0
        $this.ColumnGap = 0
        $this.Margin = [PstuiMargin]::new(0, 0)
        $this.Block = $null
        $this.Items = [System.Collections.Generic.List[PstuiGridItem]]::new()
    }

    [void] AddItem([object]$widget, [int]$row, [int]$column, [int]$rowSpan, [int]$colSpan) {
        $this.Items.Add([PstuiGridItem]::new($widget, $row, $column, $rowSpan, $colSpan))
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderInternal($area, $buffer, $null)
    }

    [void] RenderInFrame([PstuiRect]$area, [PstuiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderInternal($area, $frame.Buffer, $frame)
    }

    hidden [void] RenderInternal([PstuiRect]$area, [PstuiBuffer]$buffer, [PstuiFrame]$frame) {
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
        $inner = $inner.Inner($this.Margin)
        if ($inner.IsEmpty()) { return }

        $rowRects = [PstuiLayout]::Vertical($this.Rows).WithSpacing($this.RowGap).Split($inner)
        if ($rowRects.Length -eq 0) { return }

        foreach ($item in $this.Items) {
            if ($item.Row -ge $rowRects.Length) { continue }
            $endRow = [Math]::Min($rowRects.Length - 1, $item.Row + $item.RowSpan - 1)
            $spanRowRect = $rowRects[$item.Row]
            for ($r = $item.Row + 1; $r -le $endRow; $r++) {
                $spanRowRect = $spanRowRect.Union($rowRects[$r])
            }

            $colRects = [PstuiLayout]::Horizontal($this.Columns).WithSpacing($this.ColumnGap).Split($spanRowRect)
            if ($item.Column -ge $colRects.Length) { continue }
            $endCol = [Math]::Min($colRects.Length - 1, $item.Column + $item.ColumnSpan - 1)
            $cellRect = $colRects[$item.Column]
            for ($c = $item.Column + 1; $c -le $endCol; $c++) {
                $cellRect = $cellRect.Union($colRects[$c])
            }

            if (-not $cellRect.IsEmpty()) {
                [PstuiWidgetHelper]::RenderChild($item.Widget, $cellRect, $buffer, $frame)
            }
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        foreach ($item in $this.Items) {
            if ([PstuiWidgetHelper]::DispatchChildEvent($item.Widget, $event, $context)) {
                return $true
            }
        }
        return $false
    }
}
