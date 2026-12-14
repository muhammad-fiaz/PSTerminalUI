# Horizontal Tabs widget and interactive Menu widget

class PstuiTabs : PstuiWidget {
    [System.Collections.Generic.List[PstuiLine]]$Titles
    [int]$SelectedIndex
    [string]$Divider
    [string]$PaddingLeft
    [string]$PaddingRight
    [PstuiBlock]$Block
    [PstuiStyle]$HighlightStyle
    [bool]$Focused
    [scriptblock]$OnChange

    PstuiTabs([object[]]$titles) : base() {
        $this.Titles = [System.Collections.Generic.List[PstuiLine]]::new()
        if ($null -ne $titles) {
            foreach ($t in $titles) { $this.Titles.Add([PstuiLine]::From($t)) }
        }
        $this.SelectedIndex = 0
        $this.Divider = '|'
        $this.PaddingLeft = ' '
        $this.PaddingRight = ' '
        $this.Block = $null
        $this.HighlightStyle = [PstuiStyle]::Default().WithModifier([PstuiModifier]::Reversed)
        $this.Focused = $false
        $this.Focusable = $true
        $this.OnChange = $null
    }

    [void] SelectIndex([int]$idx, [object]$context) {
        if ($this.Titles.Count -eq 0) { return }
        $clamped = [Math]::Clamp($idx, 0, $this.Titles.Count - 1)
        if ($clamped -ne $this.SelectedIndex) {
            $this.SelectedIndex = $clamped
            if ($null -ne $this.OnChange) {
                & $this.OnChange $this.SelectedIndex $this.Titles[$clamped].ToPlainString() $this $context
            }
        }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $tabsArea = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $tabsArea = $this.Block.Inner($clipped)
        }
        if ($tabsArea.IsEmpty() -or $this.Titles.Count -eq 0) { return }

        $curX = $tabsArea.X
        $y = $tabsArea.Y
        $divW = [PstuiUnicode]::GetDisplayWidth($this.Divider)

        for ($i = 0; $i -lt $this.Titles.Count; $i++) {
            if ($curX -ge $tabsArea.Right()) { break }
            $isSel = ($i -eq $this.SelectedIndex)
            $tabStyle = if ($isSel) { $this.Style.Patch($this.HighlightStyle) } else { $this.Style }

            if (-not [string]::IsNullOrEmpty($this.PaddingLeft)) {
                $endP = $buffer.SetStringN($curX, $y, $this.PaddingLeft, $tabsArea.Right() - $curX, $tabStyle)
                $curX = $endP.X
            }
            if ($curX -lt $tabsArea.Right()) {
                $titleLine = $this.Titles[$i]
                $tw = [Math]::Min($titleLine.Width(), $tabsArea.Right() - $curX)
                $titleRect = [PstuiRect]::new($curX, $y, $tw, 1)
                $buffer.RenderTextLine($titleLine, $titleRect, $tabStyle)
                $curX += $tw
            }
            if (-not [string]::IsNullOrEmpty($this.PaddingRight) -and $curX -lt $tabsArea.Right()) {
                $endP = $buffer.SetStringN($curX, $y, $this.PaddingRight, $tabsArea.Right() - $curX, $tabStyle)
                $curX = $endP.X
            }
            if ($i -lt ($this.Titles.Count - 1) -and $divW -gt 0 -and $curX -lt $tabsArea.Right()) {
                $endP = $buffer.SetStringN($curX, $y, $this.Divider, $tabsArea.Right() - $curX, $this.Style)
                $curX = $endP.X
            }
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Titles.Count -eq 0 -or $null -eq $event) { return $false }
        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            if ($event.Key -eq [PstuiKey]::Left) { $this.SelectIndex($this.SelectedIndex - 1, $context); return $true }
            if ($event.Key -eq [PstuiKey]::Right) { $this.SelectIndex($this.SelectedIndex + 1, $context); return $true }
        }
        return $false
    }
}

class PstuiMenuItem {
    [string]$Label
    [string]$Shortcut
    [bool]$Disabled
    [bool]$IsSeparator
    [scriptblock]$Action
    [object]$Tag

    PstuiMenuItem([string]$label, [string]$shortcut, [scriptblock]$action) {
        $this.Label = if ($null -eq $label) { '' } else { $label }
        $this.Shortcut = if ($null -eq $shortcut) { '' } else { $shortcut }
        $this.Disabled = $false
        $this.IsSeparator = $false
        $this.Action = $action
        $this.Tag = $null
    }

    static [PstuiMenuItem] Separator() {
        $m = [PstuiMenuItem]::new('', '', $null)
        $m.IsSeparator = $true
        $m.Disabled = $true
        return $m
    }
}

class PstuiMenu : PstuiWidget {
    [System.Collections.Generic.List[PstuiMenuItem]]$Items
    [int]$SelectedIndex
    [PstuiOrientation]$Orientation
    [PstuiBlock]$Block
    [PstuiStyle]$HighlightStyle
    [PstuiStyle]$DisabledStyle
    [PstuiStyle]$ShortcutStyle
    [bool]$Focused
    [scriptblock]$OnSelect

    PstuiMenu([PstuiMenuItem[]]$items) : base() {
        $this.Items = [System.Collections.Generic.List[PstuiMenuItem]]::new()
        if ($null -ne $items) {
            foreach ($it in $items) {
                if ($null -ne $it) { $this.Items.Add($it) }
            }
        }
        $this.SelectedIndex = 0
        $this.Orientation = [PstuiOrientation]::Vertical
        $this.Block = $null
        $this.HighlightStyle = [PstuiStyle]::Default().WithModifier([PstuiModifier]::Reversed)
        $this.DisabledStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray)).WithModifier([PstuiModifier]::Dim)
        $this.ShortcutStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Gray))
        $this.Focused = $false
        $this.Focusable = $true
        $this.OnSelect = $null
        $this.EnsureValidSelection(1)
    }

    hidden [void] EnsureValidSelection([int]$dir) {
        if ($this.Items.Count -eq 0) { $this.SelectedIndex = -1; return }
        $idx = [Math]::Clamp($this.SelectedIndex, 0, $this.Items.Count - 1)
        for ($step = 0; $step -lt $this.Items.Count; $step++) {
            $cand = ($idx + ($step * $dir)) % $this.Items.Count
            if ($cand -lt 0) { $cand += $this.Items.Count }
            if (-not $this.Items[$cand].IsSeparator -and (-not $this.Items[$cand].Disabled)) {
                $this.SelectedIndex = $cand
                return
            }
        }
    }

    [void] MoveSelection([int]$delta) {
        if ($this.Items.Count -eq 0) { return }
        $this.SelectedIndex = ($this.SelectedIndex + $delta) % $this.Items.Count
        if ($this.SelectedIndex -lt 0) { $this.SelectedIndex += $this.Items.Count }
        $this.EnsureValidSelection($(if ($delta -ge 0) { 1 } else { -1 }))
    }

    [void] ActivateSelected([object]$context) {
        if ($this.SelectedIndex -lt 0 -or $this.SelectedIndex -ge $this.Items.Count) { return }
        $item = $this.Items[$this.SelectedIndex]
        if ($item.Disabled -or $item.IsSeparator) { return }
        if ($null -ne $item.Action) { & $item.Action $item $context }
        if ($null -ne $this.OnSelect) { & $this.OnSelect $this.SelectedIndex $item $this $context }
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
        if ($inner.IsEmpty() -or $this.Items.Count -eq 0) { return }

        if ($this.Orientation -eq [PstuiOrientation]::Horizontal) {
            $curX = $inner.X
            for ($i = 0; $i -lt $this.Items.Count; $i++) {
                if ($curX -ge $inner.Right()) { break }
                $item = $this.Items[$i]
                if ($item.IsSeparator) {
                    $endP = $buffer.SetStringN($curX, $inner.Y, ' │ ', $inner.Right() - $curX, $this.Style.Patch($this.DisabledStyle))
                    $curX = $endP.X
                    continue
                }
                $isSel = ($i -eq $this.SelectedIndex)
                $st = if ($item.Disabled) { $this.Style.Patch($this.DisabledStyle) } elseif ($isSel) { $this.Style.Patch($this.HighlightStyle) } else { $this.Style }
                $text = " $($item.Label) "
                $endP = $buffer.SetStringN($curX, $inner.Y, $text, $inner.Right() - $curX, $st)
                $curX = $endP.X + 1
            }
            return
        }

        for ($i = 0; $i -lt $this.Items.Count -and $i -lt $inner.Height; $i++) {
            $item = $this.Items[$i]
            $y = $inner.Y + $i
            $rowRect = [PstuiRect]::new($inner.X, $y, $inner.Width, 1)
            if ($item.IsSeparator) {
                $null = $buffer.SetStringN($inner.X, $y, ('─' * $inner.Width), $inner.Width, $this.Style.Patch($this.DisabledStyle))
                continue
            }
            $isSel = ($i -eq $this.SelectedIndex)
            $st = if ($item.Disabled) { $this.Style.Patch($this.DisabledStyle) } elseif ($isSel) { $this.Style.Patch($this.HighlightStyle) } else { $this.Style }
            $buffer.SetStyle($rowRect, $st)
            $prefix = if ($isSel) { '> ' } else { '  ' }
            $null = $buffer.SetStringN($inner.X, $y, "$prefix$($item.Label)", $inner.Width, $st)
            if (-not [string]::IsNullOrEmpty($item.Shortcut)) {
                $sw = [PstuiUnicode]::GetDisplayWidth($item.Shortcut)
                if ($sw + 2 -lt $inner.Width) {
                    $sx = $inner.Right() - $sw - 1
                    $scSt = if ($isSel) { $st } else { $st.Patch($this.ShortcutStyle) }
                    $null = $buffer.SetStringN($sx, $y, $item.Shortcut, $sw, $scSt)
                }
            }
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Items.Count -eq 0 -or $null -eq $event) { return $false }

        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            if ($this.Orientation -eq [PstuiOrientation]::Horizontal) {
                if ($event.Key -eq [PstuiKey]::Left) { $this.MoveSelection(-1); return $true }
                if ($event.Key -eq [PstuiKey]::Right) { $this.MoveSelection(1); return $true }
            }
            else {
                if ($event.Key -eq [PstuiKey]::Up) { $this.MoveSelection(-1); return $true }
                if ($event.Key -eq [PstuiKey]::Down) { $this.MoveSelection(1); return $true }
            }
            if ($event.Key -eq [PstuiKey]::Enter -or $event.Key -eq [PstuiKey]::Space) {
                $this.ActivateSelected($context)
                return $true
            }
        }
        elseif ($event -is [PstuiMouseEvent] -and $event.Action -eq [PstuiMouseAction]::Down -and $this.HitTest($event.X, $event.Y) -and $this.Orientation -eq [PstuiOrientation]::Vertical) {
            $inner = if ($null -ne $this.Block) { $this.Block.Inner($this.LastRenderedArea) } else { $this.LastRenderedArea }
            $row = $event.Y - $inner.Y
            if ($row -ge 0 -and $row -lt $this.Items.Count -and (-not $this.Items[$row].IsSeparator) -and (-not $this.Items[$row].Disabled)) {
                $this.SelectedIndex = $row
                $this.ActivateSelected($context)
                return $true
            }
        }
        return $false
    }
}
