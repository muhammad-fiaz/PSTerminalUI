# Composable Layout Widgets: Container, Panel, Row, Column, Flex, and Stack

class PsterminalUiContainer : PsterminalUiWidget {
    [object]$Child
    [PsterminalUiBlock]$Block
    [PsterminalUiMargin]$Margin
    [PsterminalUiPadding]$Padding
    [int]$MaxWidth
    [int]$MaxHeight
    [PsterminalUiAlignment]$HorizontalAlignment
    [PsterminalUiVerticalAlignment]$VerticalAlignment

    PsterminalUiContainer() : base() {
        $this.Child = $null
        $this.Block = $null
        $this.Margin = [PsterminalUiMargin]::new(0, 0)
        $this.Padding = [PsterminalUiPadding]::new()
        $this.MaxWidth = 0
        $this.MaxHeight = 0
        $this.HorizontalAlignment = [PsterminalUiAlignment]::Left
        $this.VerticalAlignment = [PsterminalUiVerticalAlignment]::Top
    }

    [PsterminalUiRect] ResolveChildArea([PsterminalUiRect]$area) {
        $inner = $area.Inner($this.Margin)
        if ($null -ne $this.Block) {
            $inner = $this.Block.Inner($inner)
        }
        $inner = $inner.InnerPadding($this.Padding)
        if ($inner.IsEmpty()) { return [PsterminalUiRect]::Zero() }

        $w = if ($this.MaxWidth -gt 0) { [Math]::Min($inner.Width, $this.MaxWidth) } else { $inner.Width }
        $h = if ($this.MaxHeight -gt 0) { [Math]::Min($inner.Height, $this.MaxHeight) } else { $inner.Height }

        $x = switch ($this.HorizontalAlignment) {
            ([PsterminalUiAlignment]::Center) { $inner.X + [int][Math]::Floor(($inner.Width - $w) / 2.0) }
            ([PsterminalUiAlignment]::Right) { $inner.Right() - $w }
            default { $inner.X }
        }
        $y = switch ($this.VerticalAlignment) {
            ([PsterminalUiVerticalAlignment]::Middle) { $inner.Y + [int][Math]::Floor(($inner.Height - $h) / 2.0) }
            ([PsterminalUiVerticalAlignment]::Bottom) { $inner.Bottom() - $h }
            default { $inner.Y }
        }
        return [PsterminalUiRect]::new($x, $y, $w, $h)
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

        $outer = $clipped.Inner($this.Margin)
        $buffer.SetStyle($outer, $this.Style)
        if ($null -ne $this.Block) {
            $this.Block.Render($outer, $buffer)
        }
        $childArea = $this.ResolveChildArea($clipped)
        if (-not $childArea.IsEmpty() -and $null -ne $this.Child) {
            [PsterminalUiWidgetHelper]::RenderChild($this.Child, $childArea, $buffer, $frame)
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        return [PsterminalUiWidgetHelper]::DispatchChildEvent($this.Child, $event, $context)
    }
}

class PsterminalUiPanel : PsterminalUiContainer {
    PsterminalUiPanel([string]$title, [object]$child) : base() {
        $blk = [PsterminalUiBlock]::Bordered()
        $blk.BorderType = [PsterminalUiBorderType]::Rounded
        if (-not [string]::IsNullOrEmpty($title)) {
            $blk.AddTitle($title, $null, $null)
        }
        $this.Block = $blk
        $this.Child = $child
    }
}

class PsterminalUiFlexContainer : PsterminalUiWidget {
    [PsterminalUiDirection]$Direction
    [System.Collections.Generic.List[object]]$Children
    [System.Collections.Generic.List[PsterminalUiConstraint]]$Constraints
    [int]$Spacing
    [PsterminalUiFlex]$Flex
    [PsterminalUiMargin]$Margin
    [PsterminalUiBlock]$Block

    PsterminalUiFlexContainer([PsterminalUiDirection]$direction) : base() {
        $this.Direction = $direction
        $this.Children = [System.Collections.Generic.List[object]]::new()
        $this.Constraints = [System.Collections.Generic.List[PsterminalUiConstraint]]::new()
        $this.Spacing = 0
        $this.Flex = [PsterminalUiFlex]::Start
        $this.Margin = [PsterminalUiMargin]::new(0, 0)
        $this.Block = $null
    }

    [void] AddChild([object]$widget, [PsterminalUiConstraint]$constraint) {
        $this.Children.Add($widget)
        $this.Constraints.Add($(if ($null -ne $constraint) { $constraint } else { [PsterminalUiConstraint]::Fill(1) }))
    }

    hidden [PsterminalUiConstraint[]] ResolveConstraints() {
        $count = $this.Children.Count
        $arr = [PsterminalUiConstraint[]]::new($count)
        for ($i = 0; $i -lt $count; $i++) {
            if ($i -lt $this.Constraints.Count -and $null -ne $this.Constraints[$i]) {
                $arr[$i] = $this.Constraints[$i]
            }
            elseif ($this.Children[$i] -is [PsterminalUiSpacer]) {
                $arr[$i] = [PsterminalUiConstraint]::Length($this.Children[$i].Size)
            }
            else {
                $arr[$i] = [PsterminalUiConstraint]::Fill(1)
            }
        }
        return $arr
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
        if ($inner.IsEmpty() -or $this.Children.Count -eq 0) { return }

        $layout = [PsterminalUiLayout]::new($this.Direction, $this.ResolveConstraints()).
            WithMargin($this.Margin.Horizontal, $this.Margin.Vertical).
            WithFlex($this.Flex).
            WithSpacing($this.Spacing)

        $rects = $layout.Split($inner)
        for ($i = 0; $i -lt $this.Children.Count -and $i -lt $rects.Length; $i++) {
            if (-not $rects[$i].IsEmpty()) {
                [PsterminalUiWidgetHelper]::RenderChild($this.Children[$i], $rects[$i], $buffer, $frame)
            }
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        foreach ($child in $this.Children) {
            if ([PsterminalUiWidgetHelper]::DispatchChildEvent($child, $event, $context)) {
                return $true
            }
        }
        return $false
    }
}

class PsterminalUiRow : PsterminalUiFlexContainer {
    PsterminalUiRow() : base([PsterminalUiDirection]::Horizontal) {}
}

class PsterminalUiColumn : PsterminalUiFlexContainer {
    PsterminalUiColumn() : base([PsterminalUiDirection]::Vertical) {}
}

class PsterminalUiStack : PsterminalUiWidget {
    [System.Collections.Generic.List[object]]$Children
    [PsterminalUiPadding]$Padding

    PsterminalUiStack() : base() {
        $this.Children = [System.Collections.Generic.List[object]]::new()
        $this.Padding = [PsterminalUiPadding]::new()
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

        $inner = $clipped.InnerPadding($this.Padding)
        if ($inner.IsEmpty()) { return }

        foreach ($child in $this.Children) {
            [PsterminalUiWidgetHelper]::RenderChild($child, $inner, $buffer, $frame)
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        # Dispatch top-most (last rendered) layer first
        for ($i = $this.Children.Count - 1; $i -ge 0; $i--) {
            if ([PsterminalUiWidgetHelper]::DispatchChildEvent($this.Children[$i], $event, $context)) {
                return $true
            }
        }
        return $false
    }
}
