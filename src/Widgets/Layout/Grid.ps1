# 2D Grid layout widget supporting row/column constraints, gaps, and cell spanning

class PsterminalUiGridItem {
    [object]$Widget
    [int]$Row
    [int]$Column
    [int]$RowSpan
    [int]$ColumnSpan

    PsterminalUiGridItem([object]$widget, [int]$row, [int]$column, [int]$rowSpan, [int]$colSpan) {
        $this.Widget = $widget
        $this.Row = [Math]::Max(0, $row)
        $this.Column = [Math]::Max(0, $column)
        $this.RowSpan = [Math]::Max(1, $rowSpan)
        $this.ColumnSpan = [Math]::Max(1, $colSpan)
    }
}

class PsterminalUiGrid : PsterminalUiWidget {
    [PsterminalUiConstraint[]]$Rows
    [PsterminalUiConstraint[]]$Columns
    [int]$RowGap
    [int]$ColumnGap
    [PsterminalUiMargin]$Margin
    [PsterminalUiBlock]$Block
    [System.Collections.Generic.List[PsterminalUiGridItem]]$Items

    PsterminalUiGrid() : base() {
        $this.Rows = @([PsterminalUiConstraint]::Fill(1))
        $this.Columns = @([PsterminalUiConstraint]::Fill(1))
        $this.RowGap = 0
        $this.ColumnGap = 0
        $this.Margin = [PsterminalUiMargin]::new(0, 0)
        $this.Block = $null
        $this.Items = [System.Collections.Generic.List[PsterminalUiGridItem]]::new()
    }

    [void] AddItem([object]$widget, [int]$row, [int]$column, [int]$rowSpan, [int]$colSpan) {
        $this.Items.Add([PsterminalUiGridItem]::new($widget, $row, $column, $rowSpan, $colSpan))
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $this.RenderInternal($area, $buffer, $null)
    }

    [void] RenderInFrame([PsterminalUiRect]$area, [PsterminalUiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderInternal($area, $frame.Buffer, $frame)
    }

    hidden [void] RenderInternal([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [PsterminalUiFrame]$frame) {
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

        $rowRects = [PsterminalUiLayout]::Vertical($this.Rows).WithSpacing($this.RowGap).Split($inner)
        if ($rowRects.Length -eq 0) { return }

        foreach ($item in $this.Items) {
            if ($item.Row -ge $rowRects.Length) { continue }
            $endRow = [Math]::Min($rowRects.Length - 1, $item.Row + $item.RowSpan - 1)
            $spanRowRect = $rowRects[$item.Row]
            for ($r = $item.Row + 1; $r -le $endRow; $r++) {
                $spanRowRect = $spanRowRect.Union($rowRects[$r])
            }

            $colRects = [PsterminalUiLayout]::Horizontal($this.Columns).WithSpacing($this.ColumnGap).Split($spanRowRect)
            if ($item.Column -ge $colRects.Length) { continue }
            $endCol = [Math]::Min($colRects.Length - 1, $item.Column + $item.ColumnSpan - 1)
            $cellRect = $colRects[$item.Column]
            for ($c = $item.Column + 1; $c -le $endCol; $c++) {
                $cellRect = $cellRect.Union($colRects[$c])
            }

            if (-not $cellRect.IsEmpty()) {
                [PsterminalUiWidgetHelper]::RenderChild($item.Widget, $cellRect, $buffer, $frame)
            }
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        foreach ($item in $this.Items) {
            if ([PsterminalUiWidgetHelper]::DispatchChildEvent($item.Widget, $event, $context)) {
                return $true
            }
        }
        return $false
    }
}
