# Single-line TextInput widget with grapheme cursor, horizontal scroll, masking, and validation

class PsterminalUiTextInput : PsterminalUiWidget {
    [PsterminalUiTextInputState]$State
    [string]$Placeholder
    [string]$MaskChar
    [bool]$Focused
    [PsterminalUiBlock]$Block
    [PsterminalUiStyle]$PlaceholderStyle
    [PsterminalUiStyle]$FocusedStyle
    [PsterminalUiStyle]$ErrorStyle
    [scriptblock]$Validator
    [scriptblock]$OnChange
    [scriptblock]$OnSubmit

    PsterminalUiTextInput() : base() {
        $this.State = [PsterminalUiTextInputState]::new()
        $this.Placeholder = ''
        $this.MaskChar = ''
        $this.Focused = $false
        $this.Focusable = $true
        $this.Block = $null
        $this.PlaceholderStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.FocusedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightCyan))
        $this.ErrorStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightRed))
        $this.Validator = $null
        $this.OnChange = $null
        $this.OnSubmit = $null
    }

    hidden [void] ValidateState([PsterminalUiTextInputState]$st) {
        if ($null -eq $this.Validator) {
            $st.ValidationError = ''
            return
        }
        $res = & $this.Validator $st.Text
        $st.ValidationError = if ($res -is [string]) { $res } elseif ($res -eq $false) { 'Invalid input' } else { '' }
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $this.RenderStatefulInternal($area, $buffer, $this.State, $null)
    }

    [void] RenderInFrame([PsterminalUiRect]$area, [PsterminalUiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderStatefulInternal($area, $frame.Buffer, $this.State, $frame)
    }

    [void] RenderStateful([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [object]$state) {
        $st = if ($state -is [PsterminalUiTextInputState]) { $state } else { $this.State }
        $this.RenderStatefulInternal($area, $buffer, $st, $null)
    }

    hidden [void] RenderStatefulInternal([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [PsterminalUiTextInputState]$st, [PsterminalUiFrame]$frame) {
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

        $graphemes = [PsterminalUiUnicode]::GetGraphemes($st.Text)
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
            $widths[$i] = [Math]::Max(1, [PsterminalUiUnicode]::GetGraphemeWidth($g))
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

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or (-not $this.Focused) -or $null -eq $event) {
            return $false
        }
        $st = $this.State
        $changed = $false

        if ($event -is [PsterminalUiPasteEvent]) {
            $st.InsertText($event.Text)
            $changed = $true
        }
        elseif ($event -is [PsterminalUiKeyEvent]) {
            switch ($event.Key) {
                ([PsterminalUiKey]::Backspace) {
                    $before = $st.Text
                    $st.Backspace()
                    $changed = ($st.Text -ne $before)
                }
                ([PsterminalUiKey]::Delete) {
                    $before = $st.Text
                    $st.Delete()
                    $changed = ($st.Text -ne $before)
                }
                ([PsterminalUiKey]::Left) { $st.MoveLeft(); return $true }
                ([PsterminalUiKey]::Right) { $st.MoveRight(); return $true }
                ([PsterminalUiKey]::Home) { $st.MoveHome(); return $true }
                ([PsterminalUiKey]::End) { $st.MoveEnd(); return $true }
                ([PsterminalUiKey]::Enter) {
                    $this.ValidateState($st)
                    if ($null -ne $this.OnSubmit) { & $this.OnSubmit $st.Text $this $context }
                    return $true
                }
                ([PsterminalUiKey]::Space) {
                    $st.InsertText(' ')
                    $changed = $true
                }
                ([PsterminalUiKey]::Character) {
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
