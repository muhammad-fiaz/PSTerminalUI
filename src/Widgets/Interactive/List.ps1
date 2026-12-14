# Scrollable List widget with ListState, highlight symbols, direction, and keyboard/mouse navigation

class PsterminalUiListItem {
    [PsterminalUiText]$Content
    [PsterminalUiStyle]$Style

    PsterminalUiListItem([object]$content) {
        $this.Content = [PsterminalUiText]::From($content)
        $this.Style = [PsterminalUiStyle]::Default()
    }

    PsterminalUiListItem([object]$content, [PsterminalUiStyle]$style) {
        $this.Content = [PsterminalUiText]::From($content)
        $this.Style = if ($null -eq $style) { [PsterminalUiStyle]::Default() } else { $style }
    }

    [int] Height() {
        return [Math]::Max(1, $this.Content.Height())
    }
}

class PsterminalUiList : PsterminalUiWidget {
    [System.Collections.Generic.List[PsterminalUiListItem]]$Items
    [PsterminalUiListState]$State
    [PsterminalUiBlock]$Block
    [PsterminalUiStyle]$HighlightStyle
    [string]$HighlightSymbol
    [PsterminalUiHighlightSpacing]$HighlightSpacing
    [bool]$RepeatHighlightSymbol
    [PsterminalUiListDirection]$Direction
    [int]$ScrollPadding
    [bool]$Focused
    [scriptblock]$OnSelect

    PsterminalUiList() : base() {
        $this.Items = [System.Collections.Generic.List[PsterminalUiListItem]]::new()
        $this.State = [PsterminalUiListState]::new()
        $this.Block = $null
        $this.HighlightStyle = [PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Reversed)
        $this.HighlightSymbol = '> '
        $this.HighlightSpacing = [PsterminalUiHighlightSpacing]::WhenSelected
        $this.RepeatHighlightSymbol = $false
        $this.Direction = [PsterminalUiListDirection]::TopToBottom
        $this.ScrollPadding = 0
        $this.Focused = $false
        $this.Focusable = $true
        $this.OnSelect = $null
    }

    PsterminalUiList([object[]]$items) : base() {
        $this.Items = [System.Collections.Generic.List[PsterminalUiListItem]]::new()
        if ($null -ne $items) {
            foreach ($item in $items) {
                if ($item -is [PsterminalUiListItem]) { $this.Items.Add($item) }
                else { $this.Items.Add([PsterminalUiListItem]::new($item)) }
            }
        }
        $this.State = [PsterminalUiListState]::new()
        $this.Block = $null
        $this.HighlightStyle = [PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Reversed)
        $this.HighlightSymbol = '> '
        $this.HighlightSpacing = [PsterminalUiHighlightSpacing]::WhenSelected
        $this.RepeatHighlightSymbol = $false
        $this.Direction = [PsterminalUiListDirection]::TopToBottom
        $this.ScrollPadding = 0
        $this.Focused = $false
        $this.Focusable = $true
        $this.OnSelect = $null
    }

    hidden [int[]] ComputeBounds([Nullable[int]]$selected, [int]$offset, [int]$maxHeight) {
        $count = $this.Items.Count
        if ($count -eq 0 -or $maxHeight -le 0) { return @(0, 0) }
        $first = [Math]::Clamp($offset, 0, $count - 1)
        $last = $first
        $hSum = 0

        for ($i = $first; $i -lt $count; $i++) {
            $ih = $this.Items[$i].Height()
            if ($hSum + $ih -gt $maxHeight) { break }
            $hSum += $ih
            $last++
        }

        $targetIdx = if ($null -ne $selected) {
            $s = [Math]::Clamp([int]$selected, 0, $count - 1)
            if ($this.ScrollPadding -gt 0 -and $s -ge $last - ($this.ScrollPadding)) {
                [Math]::Min($count - 1, $s + $this.ScrollPadding)
            }
            elseif ($this.ScrollPadding -gt 0 -and $s -lt $first + $this.ScrollPadding) {
                [Math]::Max(0, $s - $this.ScrollPadding)
            }
            else { $s }
        }
        else { $first }

        while ($targetIdx -ge $last -and $last -lt $count) {
            $hSum += $this.Items[$last].Height()
            $last++
            while ($hSum -gt $maxHeight -and $first -lt $last) {
                $hSum -= $this.Items[$first].Height()
                $first++
            }
        }
        while ($targetIdx -lt $first -and $first -gt 0) {
            $first--
            $hSum += $this.Items[$first].Height()
            while ($hSum -gt $maxHeight -and $last -gt $first) {
                $last--
                $hSum -= $this.Items[$last].Height()
            }
        }
        return @($first, $last)
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $this.RenderStateful($area, $buffer, $this.State)
    }

    [void] RenderStateful([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [object]$state) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $st = if ($state -is [PsterminalUiListState]) { $state } else { $this.State }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $listArea = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $listArea = $this.Block.Inner($clipped)
        }
        if ($listArea.IsEmpty() -or $this.Items.Count -eq 0) { return }

        if ($null -ne $st.Selected -and $st.Selected -ge $this.Items.Count) {
            $st.Selected = $this.Items.Count - 1
        }

        $bounds = $this.ComputeBounds($st.Selected, $st.Offset, $listArea.Height)
        $first = $bounds[0]
        $last = $bounds[1]
        $st.Offset = $first

        $showSpacing = switch ($this.HighlightSpacing) {
            ([PsterminalUiHighlightSpacing]::Always) { $true }
            ([PsterminalUiHighlightSpacing]::Never) { $false }
            default { $null -ne $st.Selected }
        }
        $symW = if ($showSpacing) {
            [Math]::Min($listArea.Width, [PsterminalUiUnicode]::GetDisplayWidth($this.HighlightSymbol))
        }
        else { 0 }

        $curYOffset = 0
        for ($i = $first; $i -lt $last; $i++) {
            $item = $this.Items[$i]
            $ih = $item.Height()
            $rowY = if ($this.Direction -eq [PsterminalUiListDirection]::BottomToTop) {
                $curYOffset += $ih
                $listArea.Bottom() - $curYOffset
            }
            else {
                $yVal = $listArea.Top() + $curYOffset
                $curYOffset += $ih
                $yVal
            }

            $rowRect = [PsterminalUiRect]::new($listArea.X, $rowY, $listArea.Width, $ih)
            $itemStyle = $this.Style.Patch($item.Style)
            $buffer.SetStyle($rowRect, $itemStyle)

            $isSel = ($null -ne $st.Selected -and [int]$st.Selected -eq $i)
            $contentRect = [PsterminalUiRect]::new($rowRect.X + $symW, $rowRect.Y, [Math]::Max(0, $rowRect.Width - $symW), $ih)

            $maxLines = [Math]::Min($item.Content.Lines.Count, $contentRect.Height)
            for ($li = 0; $li -lt $maxLines; $li++) {
                $lr = [PsterminalUiRect]::new($contentRect.X, $contentRect.Y + $li, $contentRect.Width, 1)
                $buffer.RenderTextLine($item.Content.Lines[$li], $lr, $itemStyle)
            }

            if ($isSel) {
                $buffer.SetStyle($rowRect, $this.HighlightStyle)
            }
            if ($showSpacing -and $symW -gt 0) {
                for ($li = 0; $li -lt $ih; $li++) {
                    $sym = if ($isSel -and ($li -eq 0 -or $this.RepeatHighlightSymbol)) { $this.HighlightSymbol } else { (' ' * $symW) }
                    $symSt = if ($isSel) { $itemStyle.Patch($this.HighlightStyle) } else { $itemStyle }
                    $null = $buffer.SetStringN($rowRect.X, $rowRect.Y + $li, $sym, $symW, $symSt)
                }
            }
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Items.Count -eq 0 -or $null -eq $event) { return $false }
        $st = $this.State

        if ($event -is [PsterminalUiKeyEvent] -and $this.Focused) {
            switch ($event.Key) {
                ([PsterminalUiKey]::Up) { $st.SelectPrevious($this.Items.Count); return $true }
                ([PsterminalUiKey]::Down) { $st.SelectNext($this.Items.Count); return $true }
                ([PsterminalUiKey]::Home) { $st.SelectFirst($this.Items.Count); return $true }
                ([PsterminalUiKey]::End) { $st.SelectLast($this.Items.Count); return $true }
                ([PsterminalUiKey]::PageUp) {
                    $cur = if ($null -eq $st.Selected) { 0 } else { [int]$st.Selected }
                    $st.Select([Math]::Max(0, $cur - 5))
                    return $true
                }
                ([PsterminalUiKey]::PageDown) {
                    $cur = if ($null -eq $st.Selected) { 0 } else { [int]$st.Selected }
                    $st.Select([Math]::Min($this.Items.Count - 1, $cur + 5))
                    return $true
                }
                ([PsterminalUiKey]::Enter) {
                    if ($null -ne $st.Selected -and $null -ne $this.OnSelect) {
                        & $this.OnSelect $st.Selected $this.Items[[int]$st.Selected] $this $context
                    }
                    return $true
                }
            }
        }
        elseif ($event -is [PsterminalUiMouseEvent] -and $this.HitTest($event.X, $event.Y)) {
            if ($event.Action -eq [PsterminalUiMouseAction]::ScrollUp) {
                $st.SelectPrevious($this.Items.Count); return $true
            }
            if ($event.Action -eq [PsterminalUiMouseAction]::ScrollDown) {
                $st.SelectNext($this.Items.Count); return $true
            }
            if ($event.Action -eq [PsterminalUiMouseAction]::Down -and $event.Button -eq [PsterminalUiMouseButton]::Left) {
                $inner = if ($null -ne $this.Block) { $this.Block.Inner($this.LastRenderedArea) } else { $this.LastRenderedArea }
                $rowOffset = $event.Y - $inner.Y
                $target = $st.Offset + $rowOffset
                if ($target -ge 0 -and $target -lt $this.Items.Count) {
                    $st.Select($target)
                    if ($null -ne $this.OnSelect) {
                        & $this.OnSelect $target $this.Items[$target] $this $context
                    }
                    return $true
                }
            }
        }
        return $false
    }
}
