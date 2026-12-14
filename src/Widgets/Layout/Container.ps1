# Composable Layout Widgets: Container, Panel, Row, Column, Flex, and Stack

class PstuiContainer : PstuiWidget {
    [object]$Child
    [PstuiBlock]$Block
    [PstuiMargin]$Margin
    [PstuiPadding]$Padding
    [int]$MaxWidth
    [int]$MaxHeight
    [PstuiAlignment]$HorizontalAlignment
    [PstuiVerticalAlignment]$VerticalAlignment

    PstuiContainer() : base() {
        $this.Child = $null
        $this.Block = $null
        $this.Margin = [PstuiMargin]::new(0, 0)
        $this.Padding = [PstuiPadding]::new()
        $this.MaxWidth = 0
        $this.MaxHeight = 0
        $this.HorizontalAlignment = [PstuiAlignment]::Left
        $this.VerticalAlignment = [PstuiVerticalAlignment]::Top
    }

    [PstuiRect] ResolveChildArea([PstuiRect]$area) {
        $inner = $area.Inner($this.Margin)
        if ($null -ne $this.Block) {
            $inner = $this.Block.Inner($inner)
        }
        $inner = $inner.InnerPadding($this.Padding)
        if ($inner.IsEmpty()) { return [PstuiRect]::Zero() }

        $w = if ($this.MaxWidth -gt 0) { [Math]::Min($inner.Width, $this.MaxWidth) } else { $inner.Width }
        $h = if ($this.MaxHeight -gt 0) { [Math]::Min($inner.Height, $this.MaxHeight) } else { $inner.Height }

        $x = switch ($this.HorizontalAlignment) {
            ([PstuiAlignment]::Center) { $inner.X + [int][Math]::Floor(($inner.Width - $w) / 2.0) }
            ([PstuiAlignment]::Right) { $inner.Right() - $w }
            default { $inner.X }
        }
        $y = switch ($this.VerticalAlignment) {
            ([PstuiVerticalAlignment]::Middle) { $inner.Y + [int][Math]::Floor(($inner.Height - $h) / 2.0) }
            ([PstuiVerticalAlignment]::Bottom) { $inner.Bottom() - $h }
            default { $inner.Y }
        }
        return [PstuiRect]::new($x, $y, $w, $h)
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

        $outer = $clipped.Inner($this.Margin)
        $buffer.SetStyle($outer, $this.Style)
        if ($null -ne $this.Block) {
            $this.Block.Render($outer, $buffer)
        }
        $childArea = $this.ResolveChildArea($clipped)
        if (-not $childArea.IsEmpty() -and $null -ne $this.Child) {
            [PstuiWidgetHelper]::RenderChild($this.Child, $childArea, $buffer, $frame)
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        return [PstuiWidgetHelper]::DispatchChildEvent($this.Child, $event, $context)
    }
}

class PstuiPanel : PstuiContainer {
    PstuiPanel([string]$title, [object]$child) : base() {
        $blk = [PstuiBlock]::Bordered()
        $blk.BorderType = [PstuiBorderType]::Rounded
        if (-not [string]::IsNullOrEmpty($title)) {
            $blk.AddTitle($title, $null, $null)
        }
        $this.Block = $blk
        $this.Child = $child
    }
}

class PstuiFlexContainer : PstuiWidget {
    [PstuiDirection]$Direction
    [System.Collections.Generic.List[object]]$Children
    [System.Collections.Generic.List[PstuiConstraint]]$Constraints
    [int]$Spacing
    [PstuiFlex]$Flex
    [PstuiMargin]$Margin
    [PstuiBlock]$Block

    PstuiFlexContainer([PstuiDirection]$direction) : base() {
        $this.Direction = $direction
        $this.Children = [System.Collections.Generic.List[object]]::new()
        $this.Constraints = [System.Collections.Generic.List[PstuiConstraint]]::new()
        $this.Spacing = 0
        $this.Flex = [PstuiFlex]::Start
        $this.Margin = [PstuiMargin]::new(0, 0)
        $this.Block = $null
    }

    [void] AddChild([object]$widget, [PstuiConstraint]$constraint) {
        $this.Children.Add($widget)
        $this.Constraints.Add($(if ($null -ne $constraint) { $constraint } else { [PstuiConstraint]::Fill(1) }))
    }

    hidden [PstuiConstraint[]] ResolveConstraints() {
        $count = $this.Children.Count
        $arr = [PstuiConstraint[]]::new($count)
        for ($i = 0; $i -lt $count; $i++) {
            if ($i -lt $this.Constraints.Count -and $null -ne $this.Constraints[$i]) {
                $arr[$i] = $this.Constraints[$i]
            }
            elseif ($this.Children[$i] -is [PstuiSpacer]) {
                $arr[$i] = [PstuiConstraint]::Length($this.Children[$i].Size)
            }
            else {
                $arr[$i] = [PstuiConstraint]::Fill(1)
            }
        }
        return $arr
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
        if ($inner.IsEmpty() -or $this.Children.Count -eq 0) { return }

        $layout = [PstuiLayout]::new($this.Direction, $this.ResolveConstraints()).
            WithMargin($this.Margin.Horizontal, $this.Margin.Vertical).
            WithFlex($this.Flex).
            WithSpacing($this.Spacing)

        $rects = $layout.Split($inner)
        for ($i = 0; $i -lt $this.Children.Count -and $i -lt $rects.Length; $i++) {
            if (-not $rects[$i].IsEmpty()) {
                [PstuiWidgetHelper]::RenderChild($this.Children[$i], $rects[$i], $buffer, $frame)
            }
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        foreach ($child in $this.Children) {
            if ([PstuiWidgetHelper]::DispatchChildEvent($child, $event, $context)) {
                return $true
            }
        }
        return $false
    }
}

class PstuiRow : PstuiFlexContainer {
    PstuiRow() : base([PstuiDirection]::Horizontal) {}
}

class PstuiColumn : PstuiFlexContainer {
    PstuiColumn() : base([PstuiDirection]::Vertical) {}
}

class PstuiStack : PstuiWidget {
    [System.Collections.Generic.List[object]]$Children
    [PstuiPadding]$Padding

    PstuiStack() : base() {
        $this.Children = [System.Collections.Generic.List[object]]::new()
        $this.Padding = [PstuiPadding]::new()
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

        $inner = $clipped.InnerPadding($this.Padding)
        if ($inner.IsEmpty()) { return }

        foreach ($child in $this.Children) {
            [PstuiWidgetHelper]::RenderChild($child, $inner, $buffer, $frame)
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        # Dispatch top-most (last rendered) layer first
        for ($i = $this.Children.Count - 1; $i -ge 0; $i--) {
            if ([PstuiWidgetHelper]::DispatchChildEvent($this.Children[$i], $event, $context)) {
                return $true
            }
        }
        return $false
    }
}
