# Single-line TextInput widget with grapheme cursor, horizontal scroll, masking, and validation

class PstuiTextInput : PstuiWidget {
    [PstuiTextInputState]$State
    [string]$Placeholder
    [string]$MaskChar
    [bool]$Focused
    [PstuiBlock]$Block
    [PstuiStyle]$PlaceholderStyle
    [PstuiStyle]$FocusedStyle
    [PstuiStyle]$ErrorStyle
    [scriptblock]$Validator
    [scriptblock]$OnChange
    [scriptblock]$OnSubmit

    PstuiTextInput() : base() {
        $this.State = [PstuiTextInputState]::new()
        $this.Placeholder = ''
        $this.MaskChar = ''
        $this.Focused = $false
        $this.Focusable = $true
        $this.Block = $null
        $this.PlaceholderStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
        $this.FocusedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightCyan))
        $this.ErrorStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightRed))
        $this.Validator = $null
        $this.OnChange = $null
        $this.OnSubmit = $null
    }

    hidden [void] ValidateState([PstuiTextInputState]$st) {
        if ($null -eq $this.Validator) {
            $st.ValidationError = ''
            return
        }
        $res = & $this.Validator $st.Text
        $st.ValidationError = if ($res -is [string]) { $res } elseif ($res -eq $false) { 'Invalid input' } else { '' }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderStatefulInternal($area, $buffer, $this.State, $null)
    }

    [void] RenderInFrame([PstuiRect]$area, [PstuiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderStatefulInternal($area, $frame.Buffer, $this.State, $frame)
    }

    [void] RenderStateful([PstuiRect]$area, [PstuiBuffer]$buffer, [object]$state) {
        $st = if ($state -is [PstuiTextInputState]) { $state } else { $this.State }
        $this.RenderStatefulInternal($area, $buffer, $st, $null)
    }

    hidden [void] RenderStatefulInternal([PstuiRect]$area, [PstuiBuffer]$buffer, [PstuiTextInputState]$st, [PstuiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $activeStyle = if (-not [string]::IsNullOrEmpty($st.ValidationError)) {
            $this.Style.Patch($this.ErrorStyle)
        }
        elseif ($this.Focused) {
            $this.Style.Patch($this.FocusedStyle)
        }
        else {
            $this.Style
        }

        $buffer.SetStyle($clipped, $activeStyle)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty()) { return }

        $graphemes = [PstuiUnicode]::GetGraphemes($st.Text)
        $count = $graphemes.Count
        $st.CursorIndex = [Math]::Clamp($st.CursorIndex, 0, $count)

        if ($count -eq 0 -and (-not [string]::IsNullOrEmpty($this.Placeholder))) {
            $null = $buffer.SetStringN($inner.X, $inner.Y, $this.Placeholder, $inner.Width, $this.Style.Patch($this.PlaceholderStyle))
            if ($this.Focused -and $null -ne $frame) {
                $frame.SetCursorPosition($inner.X, $inner.Y)
            }
            return
        }

        # Display graphemes (masked if MaskChar is set)
        $displayGraphemes = [string[]]::new($count)
        $widths = [int[]]::new($count)
        for ($i = 0; $i -lt $count; $i++) {
            $g = if (-not [string]::IsNullOrEmpty($this.MaskChar)) { $this.MaskChar } else { $graphemes[$i] }
            $displayGraphemes[$i] = $g
            $widths[$i] = [Math]::Max(1, [PstuiUnicode]::GetGraphemeWidth($g))
        }

        # Keep cursor within horizontal scroll window
        $st.ScrollOffset = [Math]::Clamp($st.ScrollOffset, 0, $count)
        if ($st.CursorIndex -lt $st.ScrollOffset) {
            $st.ScrollOffset = $st.CursorIndex
        }

        $measureWidth = {
            param([int]$fromIdx, [int]$toIdx)
            $sum = 0
            for ($k = $fromIdx; $k -lt $toIdx; $k++) { $sum += $widths[$k] }
            return $sum
        }

        while ($st.ScrollOffset -lt $st.CursorIndex -and (& $measureWidth $st.ScrollOffset $st.CursorIndex) -ge $inner.Width) {
            $st.ScrollOffset++
        }

        $curX = $inner.X
        $cursorScreenX = $inner.X
        for ($i = $st.ScrollOffset; $i -lt $count; $i++) {
            if ($i -eq $st.CursorIndex) { $cursorScreenX = $curX }
            $gw = $widths[$i]
            if (($curX - $inner.X + $gw) -gt $inner.Width) { break }
            $null = $buffer.SetStringN($curX, $inner.Y, $displayGraphemes[$i], $gw, $activeStyle)
            $curX += $gw
        }
        if ($st.CursorIndex -eq $count) {
            $cursorScreenX = [Math]::Min($inner.Right() - 1, $curX)
        }

        if ($this.Focused -and $null -ne $frame) {
            $frame.SetCursorPosition($cursorScreenX, $inner.Y)
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or (-not $this.Focused) -or $null -eq $event) {
            return $false
        }
        $st = $this.State
        $changed = $false

        if ($event -is [PstuiPasteEvent]) {
            $st.InsertText($event.Text)
            $changed = $true
        }
        elseif ($event -is [PstuiKeyEvent]) {
            switch ($event.Key) {
                ([PstuiKey]::Backspace) {
                    $before = $st.Text
                    $st.Backspace()
                    $changed = ($st.Text -ne $before)
                }
                ([PstuiKey]::Delete) {
                    $before = $st.Text
                    $st.Delete()
                    $changed = ($st.Text -ne $before)
                }
                ([PstuiKey]::Left) { $st.MoveLeft(); return $true }
                ([PstuiKey]::Right) { $st.MoveRight(); return $true }
                ([PstuiKey]::Home) { $st.MoveHome(); return $true }
                ([PstuiKey]::End) { $st.MoveEnd(); return $true }
                ([PstuiKey]::Enter) {
                    $this.ValidateState($st)
                    if ($null -ne $this.OnSubmit) { & $this.OnSubmit $st.Text $this $context }
                    return $true
                }
                ([PstuiKey]::Space) {
                    $st.InsertText(' ')
                    $changed = $true
                }
                ([PstuiKey]::Character) {
                    if (-not $event.HasCtrl() -and (-not $event.HasAlt()) -and (-not [string]::IsNullOrEmpty($event.Character))) {
                        $st.InsertText($event.Character)
                        $changed = $true
                    }
                    elseif ($event.HasCtrl() -and $event.Character -eq 'u') {
                        $st.Text = ''
                        $st.CursorIndex = 0
                        $st.ScrollOffset = 0
                        $changed = $true
                    }
                }
                default { return $false }
            }
        }

        if ($changed) {
            $this.ValidateState($st)
            if ($null -ne $this.OnChange) { & $this.OnChange $st.Text $this $context }
            return $true
        }
        return $false
    }
}
