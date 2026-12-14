# Checkbox and RadioGroup toggle widgets

class PsterminalUiCheckbox : PsterminalUiWidget {
    [string]$Label
    [bool]$Checked
    [bool]$Focused
    [bool]$Unicode
    [PsterminalUiStyle]$FocusedStyle
    [PsterminalUiStyle]$CheckedStyle
    [scriptblock]$OnChange

    PsterminalUiCheckbox([string]$label, [bool]$checked) : base() {
        $this.Label = if ($null -eq $label) { '' } else { $label }
        $this.Checked = $checked
        $this.Focused = $false
        $this.Focusable = $true
        $this.Unicode = $true
        $this.FocusedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)).WithModifier([PsterminalUiModifier]::Bold)
        $this.CheckedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightGreen))
        $this.OnChange = $null
    }

    [void] Toggle([object]$context) {
        $this.Checked = -not $this.Checked
        if ($null -ne $this.OnChange) {
            & $this.OnChange $this.Checked $this $context
        }
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $st = if ($this.Focused) { $this.Style.Patch($this.FocusedStyle) } else { $this.Style }
        $buffer.SetStyle($clipped, $st)

        $box = if ($this.Checked) {
            if ($this.Unicode) { '[✓]' } else { '[x]' }
        }
        else { '[ ]' }
        $boxStyle = if ($this.Checked) { $st.Patch($this.CheckedStyle) } else { $st }
        $endPos = $buffer.SetStringN($clipped.X, $clipped.Y, $box, $clipped.Width, $boxStyle)
        if (-not [string]::IsNullOrEmpty($this.Label) -and $endPos.X -lt $clipped.Right()) {
            $null = $buffer.SetStringN($endPos.X, $clipped.Y, " $($this.Label)", $clipped.Right() - $endPos.X, $st)
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $null -eq $event) { return $false }
        if ($event -is [PsterminalUiKeyEvent] -and $this.Focused -and ($event.Key -eq [PsterminalUiKey]::Space -or $event.Key -eq [PsterminalUiKey]::Enter)) {
            $this.Toggle($context)
            return $true
        }
        if ($event -is [PsterminalUiMouseEvent] -and $event.Action -eq [PsterminalUiMouseAction]::Down -and $event.Button -eq [PsterminalUiMouseButton]::Left -and $this.HitTest($event.X, $event.Y)) {
            $this.Toggle($context)
            return $true
        }
        return $false
    }
}

class PsterminalUiRadioGroup : PsterminalUiWidget {
    [string[]]$Options
    [int]$SelectedIndex
    [PsterminalUiOrientation]$Orientation
    [bool]$Focused
    [bool]$Unicode
    [PsterminalUiBlock]$Block
    [PsterminalUiStyle]$SelectedStyle
    [PsterminalUiStyle]$FocusedStyle
    [scriptblock]$OnChange

    PsterminalUiRadioGroup([string[]]$options) : base() {
        if ($null -eq $options) { $this.Options = [string[]]::new(0) }
        else { $this.Options = $options }
        $this.SelectedIndex = 0
        $this.Orientation = [PsterminalUiOrientation]::Vertical
        $this.Focused = $false
        $this.Focusable = $true
        $this.Unicode = $true
        $this.Block = $null
        $this.SelectedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightGreen)).WithModifier([PsterminalUiModifier]::Bold)
        $this.FocusedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)).WithModifier([PsterminalUiModifier]::Bold)
        $this.OnChange = $null
    }

    [string] SelectedOption() {
        if ($this.SelectedIndex -ge 0 -and $this.SelectedIndex -lt $this.Options.Length) {
            return $this.Options[$this.SelectedIndex]
        }
        return ''
    }

    [void] SelectIndex([int]$idx, [object]$context) {
        if ($this.Options.Length -eq 0) { return }
        $clamped = [Math]::Clamp($idx, 0, $this.Options.Length - 1)
        if ($clamped -ne $this.SelectedIndex) {
            $this.SelectedIndex = $clamped
            if ($null -ne $this.OnChange) {
                & $this.OnChange $this.SelectedIndex $this.SelectedOption() $this $context
            }
        }
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $baseSt = if ($this.Focused) { $this.Style.Patch($this.FocusedStyle) } else { $this.Style }
        $buffer.SetStyle($clipped, $baseSt)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty() -or $this.Options.Length -eq 0) { return }

        $onMark = if ($this.Unicode) { '(●)' } else { '(*)' }
        $offMark = '( )'

        if ($this.Orientation -eq [PsterminalUiOrientation]::Horizontal) {
            $curX = $inner.X
            for ($i = 0; $i -lt $this.Options.Length; $i++) {
                if ($curX -ge $inner.Right()) { break }
                $isSel = ($i -eq $this.SelectedIndex)
                $marker = if ($isSel) { $onMark } else { $offMark }
                $itemSt = if ($isSel) { $baseSt.Patch($this.SelectedStyle) } else { $this.Style }
                $txt = "$marker $($this.Options[$i])  "
                $endP = $buffer.SetStringN($curX, $inner.Y, $txt, $inner.Right() - $curX, $itemSt)
                $curX = $endP.X
            }
            return
        }

        for ($i = 0; $i -lt $this.Options.Length -and $i -lt $inner.Height; $i++) {
            $isSel = ($i -eq $this.SelectedIndex)
            $marker = if ($isSel) { $onMark } else { $offMark }
            $itemSt = if ($isSel) { $baseSt.Patch($this.SelectedStyle) } else { $this.Style }
            $null = $buffer.SetStringN($inner.X, $inner.Y + $i, "$marker $($this.Options[$i])", $inner.Width, $itemSt)
        }
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Options.Length -eq 0 -or $null -eq $event) { return $false }

        if ($event -is [PsterminalUiKeyEvent] -and $this.Focused) {
            switch ($event.Key) {
                ([PsterminalUiKey]::Up) { $this.SelectIndex($this.SelectedIndex - 1, $context); return $true }
                ([PsterminalUiKey]::Left) { $this.SelectIndex($this.SelectedIndex - 1, $context); return $true }
                ([PsterminalUiKey]::Down) { $this.SelectIndex($this.SelectedIndex + 1, $context); return $true }
                ([PsterminalUiKey]::Right) { $this.SelectIndex($this.SelectedIndex + 1, $context); return $true }
                ([PsterminalUiKey]::Space) { $this.SelectIndex(($this.SelectedIndex + 1) % $this.Options.Length, $context); return $true }
            }
        }
        elseif ($event -is [PsterminalUiMouseEvent] -and $event.Action -eq [PsterminalUiMouseAction]::Down -and $this.HitTest($event.X, $event.Y)) {
            if ($this.Orientation -eq [PsterminalUiOrientation]::Vertical) {
                $inner = if ($null -ne $this.Block) { $this.Block.Inner($this.LastRenderedArea) } else { $this.LastRenderedArea }
                $row = $event.Y - $inner.Y
                if ($row -ge 0 -and $row -lt $this.Options.Length) {
                    $this.SelectIndex($row, $context)
                    return $true
                }
            }
        }
        return $false
    }
}

