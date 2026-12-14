# Checkbox and RadioGroup toggle widgets

class PstuiCheckbox : PstuiWidget {
    [string]$Label
    [bool]$Checked
    [bool]$Focused
    [bool]$Unicode
    [PstuiStyle]$FocusedStyle
    [PstuiStyle]$CheckedStyle
    [scriptblock]$OnChange

    PstuiCheckbox([string]$label, [bool]$checked) : base() {
        $this.Label = if ($null -eq $label) { '' } else { $label }
        $this.Checked = $checked
        $this.Focused = $false
        $this.Focusable = $true
        $this.Unicode = $true
        $this.FocusedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
        $this.CheckedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightGreen))
        $this.OnChange = $null
    }

    [void] Toggle([object]$context) {
        $this.Checked = -not $this.Checked
        if ($null -ne $this.OnChange) {
            & $this.OnChange $this.Checked $this $context
        }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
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

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $null -eq $event) { return $false }
        if ($event -is [PstuiKeyEvent] -and $this.Focused -and ($event.Key -eq [PstuiKey]::Space -or $event.Key -eq [PstuiKey]::Enter)) {
            $this.Toggle($context)
            return $true
        }
        if ($event -is [PstuiMouseEvent] -and $event.Action -eq [PstuiMouseAction]::Down -and $event.Button -eq [PstuiMouseButton]::Left -and $this.HitTest($event.X, $event.Y)) {
            $this.Toggle($context)
            return $true
        }
        return $false
    }
}

class PstuiRadioGroup : PstuiWidget {
    [string[]]$Options
    [int]$SelectedIndex
    [PstuiOrientation]$Orientation
    [bool]$Focused
    [bool]$Unicode
    [PstuiBlock]$Block
    [PstuiStyle]$SelectedStyle
    [PstuiStyle]$FocusedStyle
    [scriptblock]$OnChange

    PstuiRadioGroup([string[]]$options) : base() {
        if ($null -eq $options) { $this.Options = [string[]]::new(0) }
        else { $this.Options = $options }
        $this.SelectedIndex = 0
        $this.Orientation = [PstuiOrientation]::Vertical
        $this.Focused = $false
        $this.Focusable = $true
        $this.Unicode = $true
        $this.Block = $null
        $this.SelectedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightGreen)).WithModifier([PstuiModifier]::Bold)
        $this.FocusedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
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

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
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

        if ($this.Orientation -eq [PstuiOrientation]::Horizontal) {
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

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $this.Options.Length -eq 0 -or $null -eq $event) { return $false }

        if ($event -is [PstuiKeyEvent] -and $this.Focused) {
            switch ($event.Key) {
                ([PstuiKey]::Up) { $this.SelectIndex($this.SelectedIndex - 1, $context); return $true }
                ([PstuiKey]::Left) { $this.SelectIndex($this.SelectedIndex - 1, $context); return $true }
                ([PstuiKey]::Down) { $this.SelectIndex($this.SelectedIndex + 1, $context); return $true }
                ([PstuiKey]::Right) { $this.SelectIndex($this.SelectedIndex + 1, $context); return $true }
                ([PstuiKey]::Space) { $this.SelectIndex(($this.SelectedIndex + 1) % $this.Options.Length, $context); return $true }
            }
        }
        elseif ($event -is [PstuiMouseEvent] -and $event.Action -eq [PstuiMouseAction]::Down -and $this.HitTest($event.X, $event.Y)) {
            if ($this.Orientation -eq [PstuiOrientation]::Vertical) {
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

