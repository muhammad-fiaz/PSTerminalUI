# Scrollbar and scrollable Viewport container widgets

class PstuiScrollbar : PstuiWidget {
    [PstuiScrollbarOrientation]$Orientation
    [PstuiScrollbarState]$State
    [string]$ThumbSymbol
    [string]$TrackSymbol
    [string]$BeginSymbol
    [string]$EndSymbol
    [PstuiStyle]$ThumbStyle
    [PstuiStyle]$TrackStyle

    PstuiScrollbar([PstuiScrollbarOrientation]$orientation) : base() {
        $this.Orientation = $orientation
        $this.State = [PstuiScrollbarState]::new()
        $isVert = ($orientation -eq [PstuiScrollbarOrientation]::VerticalLeft -or $orientation -eq [PstuiScrollbarOrientation]::VerticalRight)
        $this.ThumbSymbol = '█'
        $this.TrackSymbol = if ($isVert) { '║' } else { '═' }
        $this.BeginSymbol = if ($isVert) { '▲' } else { '◄' }
        $this.EndSymbol = if ($isVert) { '▼' } else { '►' }
        $this.ThumbStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan))
        $this.TrackStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderStateful($area, $buffer, $this.State)
    }

    [void] RenderStateful([PstuiRect]$area, [PstuiBuffer]$buffer, [object]$state) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $st = if ($state -is [PstuiScrollbarState]) { $state } else { $this.State }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty() -or $st.ContentLength -le 0) { return }

        $isVert = ($this.Orientation -eq [PstuiScrollbarOrientation]::VerticalLeft -or $this.Orientation -eq [PstuiScrollbarOrientation]::VerticalRight)
        $len = if ($isVert) { $clipped.Height } else { $clipped.Width }
        if ($len -le 0) { return }

        $hasEnds = ($len -ge 3) -and (-not [string]::IsNullOrEmpty($this.BeginSymbol)) -and (-not [string]::IsNullOrEmpty($this.EndSymbol))
        $trackStart = if ($hasEnds) { 1 } else { 0 }
        $trackLen = if ($hasEnds) { $len - 2 } else { $len }
        if ($trackLen -le 0) { return }

        $viewportLen = if ($st.ViewportContentLength -gt 0) { $st.ViewportContentLength } else { $trackLen }
        $thumbSize = [Math]::Clamp([int][Math]::Round(($viewportLen / [double][Math]::Max(1, $st.ContentLength)) * $trackLen), 1, $trackLen)
        $maxPos = [Math]::Max(1, $st.MaxPosition())
        $posRatio = [Math]::Clamp($st.Position / [double]$maxPos, 0.0, 1.0)
        $thumbOffset = [int][Math]::Round($posRatio * [Math]::Max(0, $trackLen - $thumbSize))

        $putAt = {
            param([int]$offset, [string]$sym, [PstuiStyle]$s)
            $px = if ($isVert) {
                if ($this.Orientation -eq [PstuiScrollbarOrientation]::VerticalRight) { $clipped.Right() - 1 } else { $clipped.Left() }
            }
            else { $clipped.Left() + $offset }
            $py = if ($isVert) { $clipped.Top() + $offset } else {
                if ($this.Orientation -eq [PstuiScrollbarOrientation]::HorizontalBottom) { $clipped.Bottom() - 1 } else { $clipped.Top() }
            }
            $c = $buffer.TryGetCell($px, $py)
            if ($null -ne $c) { $null = $c.SetSymbol($sym).SetStyle($this.Style.Patch($s)) }
        }

        if ($hasEnds) {
            & $putAt 0 $this.BeginSymbol $this.TrackStyle
            & $putAt ($len - 1) $this.EndSymbol $this.TrackStyle
        }

        for ($i = 0; $i -lt $trackLen; $i++) {
            $isThumb = ($i -ge $thumbOffset -and $i -lt ($thumbOffset + $thumbSize))
            if ($isThumb) {
                & $putAt ($trackStart + $i) $this.ThumbSymbol $this.ThumbStyle
            }
            else {
                & $putAt ($trackStart + $i) $this.TrackSymbol $this.TrackStyle
            }
        }
    }
}

class PstuiViewport : PstuiWidget {
    [object]$Child
    [int]$ContentWidth
    [int]$ContentHeight
    [PstuiViewportState]$State
    [PstuiBlock]$Block
    [bool]$ShowVerticalScrollbar
    [bool]$Focused

    PstuiViewport([object]$child, [int]$contentWidth, [int]$contentHeight) : base() {
        $this.Child = $child
        $this.ContentWidth = [Math]::Max(1, $contentWidth)
        $this.ContentHeight = [Math]::Max(1, $contentHeight)
        $this.State = [PstuiViewportState]::new()
        $this.Block = $null
        $this.ShowVerticalScrollbar = $true
        $this.Focused = $false
        $this.Focusable = $true
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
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

        $needsSb = $this.ShowVerticalScrollbar -and $this.ContentHeight -gt $inner.Height -and $inner.Width -ge 3
        $viewW = if ($needsSb) { $inner.Width - 1 } else { $inner.Width }
        $viewH = $inner.Height

        $maxOffX = [Math]::Max(0, $this.ContentWidth - $viewW)
        $maxOffY = [Math]::Max(0, $this.ContentHeight - $viewH)
        $this.State.OffsetX = [Math]::Clamp($this.State.OffsetX, 0, $maxOffX)
        $this.State.OffsetY = [Math]::Clamp($this.State.OffsetY, 0, $maxOffY)

        if ($null -ne $this.Child) {
            $virtW = [Math]::Max($viewW, $this.ContentWidth)
            $virtH = [Math]::Max($viewH, $this.ContentHeight)
            $virtRect = [PstuiRect]::new(0, 0, $virtW, $virtH)
            $virtBuf = [PstuiBuffer]::Empty($virtRect)
            [PstuiWidgetHelper]::RenderChild($this.Child, $virtRect, $virtBuf, $null)

            for ($y = 0; $y -lt $viewH; $y++) {
                for ($x = 0; $x -lt $viewW; $x++) {
                    $src = $virtBuf.TryGetCell($this.State.OffsetX + $x, $this.State.OffsetY + $y)
                    $dst = $buffer.TryGetCell($inner.X + $x, $inner.Y + $y)
                    if ($null -ne $src -and $null -ne $dst) {
                        $dst.CopyFrom($src)
                    }
                }
            }
        }

        if ($needsSb) {
            $sb = [PstuiScrollbar]::new([PstuiScrollbarOrientation]::VerticalRight)
            $sbState = [PstuiScrollbarState]::new($this.ContentHeight)
            $sbState.ViewportContentLength = $viewH
            $sbState.Position = $this.State.OffsetY
            $sb.RenderStateful([PstuiRect]::new($inner.Right() - 1, $inner.Y, 1, $inner.Height), $buffer, $sbState)
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $null -eq $event) { return $false }
        $inner = if ($null -ne $this.Block) { $this.Block.Inner($this.LastRenderedArea) } else { $this.LastRenderedArea }
        $maxX = [Math]::Max(0, $this.ContentWidth - [Math]::Max(1, $inner.Width - 1))
        $maxY = [Math]::Max(0, $this.ContentHeight - [Math]::Max(1, $inner.Height))

        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            switch ($event.Key) {
                ([PstuiKey]::Up) { $this.State.ScrollBy(0, -1, $maxX, $maxY); return $true }
                ([PstuiKey]::Down) { $this.State.ScrollBy(0, 1, $maxX, $maxY); return $true }
                ([PstuiKey]::Left) { $this.State.ScrollBy(-1, 0, $maxX, $maxY); return $true }
                ([PstuiKey]::Right) { $this.State.ScrollBy(1, 0, $maxX, $maxY); return $true }
                ([PstuiKey]::PageUp) { $this.State.ScrollBy(0, -[Math]::Max(1, $inner.Height), $maxX, $maxY); return $true }
                ([PstuiKey]::PageDown) { $this.State.ScrollBy(0, [Math]::Max(1, $inner.Height), $maxX, $maxY); return $true }
                ([PstuiKey]::Home) { $this.State.OffsetY = 0; return $true }
                ([PstuiKey]::End) { $this.State.OffsetY = $maxY; return $true }
            }
        }
        elseif ($event -is [PstuiMouseEvent] -and $this.HitTest($event.X, $event.Y)) {
            if ($event.Action -eq [PstuiMouseAction]::ScrollUp) { $this.State.ScrollBy(0, -2, $maxX, $maxY); return $true }
            if ($event.Action -eq [PstuiMouseAction]::ScrollDown) { $this.State.ScrollBy(0, 2, $maxX, $maxY); return $true }
        }
        return [PstuiWidgetHelper]::DispatchChildEvent($this.Child, $event, $context)
    }
}
