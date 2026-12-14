# Inline Select and expandable Dropdown overlay widgets

class PstuiSelect : PstuiWidget {
    [string[]]$Options
    [int]$SelectedIndex
    [bool]$Focused
    [PstuiStyle]$FocusedStyle
    [scriptblock]$OnChange

    PstuiSelect([string[]]$options) : base() {
        if ($null -eq $options) { $this.Options = [string[]]::new(0) }
        else { $this.Options = $options }
        $this.SelectedIndex = 0
        $this.Focused = $false
        $this.Focusable = $true
        $this.FocusedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
        $this.OnChange = $null
    }

    [string] SelectedValue() {
        if ($this.SelectedIndex -ge 0 -and $this.SelectedIndex -lt $this.Options.Length) {
            return $this.Options[$this.SelectedIndex]
        }
        return ''
    }

    [void] Step([int]$delta, [object]$context) {
        if ($this.Options.Length -eq 0) { return }
        $next = ($this.SelectedIndex + $delta) % $this.Options.Length
        if ($next -lt 0) { $next += $this.Options.Length }
        $this.SelectedIndex = $next
        if ($null -ne $this.OnChange) {
            & $this.OnChange $this.SelectedIndex $this.SelectedValue() $this $context
        }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $st = if ($this.Focused) { $this.Style.Patch($this.FocusedStyle) } else { $this.Style }
        $buffer.SetStyle($clipped, $st)
        $val = $this.SelectedValue()
        $text = "< $val >"
        $null = $buffer.SetStringN($clipped.X, $clipped.Y, $text, $clipped.Width, $st)
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Options.Length -eq 0 -or $null -eq $event) { return $false }
        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            switch ($event.Key) {
                ([PstuiKey]::Left) { $this.Step(-1, $context); return $true }
                ([PstuiKey]::Right) { $this.Step(1, $context); return $true }
                ([PstuiKey]::Space) { $this.Step(1, $context); return $true }
                ([PstuiKey]::Enter) { $this.Step(1, $context); return $true }
            }
        }
        return $false
    }
}

class PstuiDropdown : PstuiWidget {
    [string[]]$Options
    [PstuiDropdownState]$State
    [string]$Placeholder
    [bool]$Focused
    [int]$MaxMenuHeight
    [PstuiStyle]$FocusedStyle
    [PstuiStyle]$HighlightStyle
    [PstuiBorderType]$MenuBorderType
    [scriptblock]$OnChange

    PstuiDropdown([string[]]$options) : base() {
        if ($null -eq $options) { $this.Options = [string[]]::new(0) }
        else { $this.Options = $options }
        $this.State = [PstuiDropdownState]::new()
        $this.Placeholder = 'Select...'
        $this.Focused = $false
        $this.Focusable = $true
        $this.MaxMenuHeight = 6
        $this.FocusedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
        $this.HighlightStyle = [PstuiStyle]::Default().WithModifier([PstuiModifier]::Reversed)
        $this.MenuBorderType = [PstuiBorderType]::Rounded
        $this.OnChange = $null
    }

    [string] SelectedValue() {
        $idx = $this.State.SelectedIndex
        if ($idx -ge 0 -and $idx -lt $this.Options.Length) {
            return $this.Options[$idx]
        }
        return $this.Placeholder
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $st = if ($this.Focused) { $this.Style.Patch($this.FocusedStyle) } else { $this.Style }
        $buffer.SetStyle([PstuiRect]::new($clipped.X, $clipped.Y, $clipped.Width, 1), $st)
        $arrow = if ($this.State.IsOpen) { '▲' } else { '▼' }
        $label = "$($this.SelectedValue())"
        $null = $buffer.SetStringN($clipped.X, $clipped.Y, "$label $arrow", $clipped.Width, $st)

        if ($this.State.IsOpen -and $this.Options.Length -gt 0) {
            $menuH = [Math]::Min($this.Options.Length + 2, $this.MaxMenuHeight + 2)
            $availBelow = $buffer.Area.Bottom() - ($clipped.Y + 1)
            $menuY = if ($availBelow -ge $menuH -or $clipped.Y -lt $menuH) {
                $clipped.Y + 1
            }
            else {
                $clipped.Y - $menuH
            }
            $menuRect = [PstuiRect]::new($clipped.X, $menuY, $clipped.Width, $menuH).Intersection($buffer.Area)
            if ($menuRect.Height -lt 3 -or $menuRect.Width -lt 3) { return }

            $clr = [PstuiClear]::new()
            $clr.Style = $this.Style
            $clr.Render($menuRect, $buffer)

            $blk = [PstuiBlock]::Bordered()
            $blk.BorderType = $this.MenuBorderType
            $blk.BorderStyle = $st
            $blk.Render($menuRect, $buffer)
            $inner = $blk.Inner($menuRect)
            if ($inner.IsEmpty()) { return }

            $hi = [Math]::Clamp($this.State.HighlightedIndex, 0, $this.Options.Length - 1)
            $this.State.HighlightedIndex = $hi
            if ($hi -lt $this.State.Offset) { $this.State.Offset = $hi }
            if ($hi -ge ($this.State.Offset + $inner.Height)) { $this.State.Offset = $hi - $inner.Height + 1 }

            for ($r = 0; $r -lt $inner.Height; $r++) {
                $optIdx = $this.State.Offset + $r
                if ($optIdx -ge $this.Options.Length) { break }
                $rowRect = [PstuiRect]::new($inner.X, $inner.Y + $r, $inner.Width, 1)
                $rowSt = if ($optIdx -eq $hi) { $this.Style.Patch($this.HighlightStyle) } else { $this.Style }
                $buffer.SetStyle($rowRect, $rowSt)
                $null = $buffer.SetStringN($inner.X, $inner.Y + $r, $this.Options[$optIdx], $inner.Width, $rowSt)
            }
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Options.Length -eq 0 -or $null -eq $event) { return $false }

        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            if (-not $this.State.IsOpen) {
                if ($event.Key -eq [PstuiKey]::Enter -or $event.Key -eq [PstuiKey]::Space -or $event.Key -eq [PstuiKey]::Down) {
                    $this.State.IsOpen = $true
                    $this.State.HighlightedIndex = $this.State.SelectedIndex
                    return $true
                }
                return $false
            }
            switch ($event.Key) {
                ([PstuiKey]::Escape) { $this.State.IsOpen = $false; return $true }
                ([PstuiKey]::Up) { $this.State.HighlightedIndex = [Math]::Max(0, $this.State.HighlightedIndex - 1); return $true }
                ([PstuiKey]::Down) { $this.State.HighlightedIndex = [Math]::Min($this.Options.Length - 1, $this.State.HighlightedIndex + 1); return $true }
                ([PstuiKey]::Enter) {
                    $this.State.SelectedIndex = $this.State.HighlightedIndex
                    $this.State.IsOpen = $false
                    if ($null -ne $this.OnChange) {
                        & $this.OnChange $this.State.SelectedIndex $this.SelectedValue() $this $context
                    }
                    return $true
                }
            }
        }
        elseif ($event -is [PstuiMouseEvent] -and $event.Action -eq [PstuiMouseAction]::Down -and $this.HitTest($event.X, $event.Y)) {
            $this.State.IsOpen = -not $this.State.IsOpen
            return $true
        }
        return $false
    }
}

