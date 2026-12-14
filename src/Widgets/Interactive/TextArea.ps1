# Multi-line TextArea editor widget

class PstuiTextArea : PstuiWidget {
    [PstuiTextAreaState]$State
    [bool]$Focused
    [bool]$ShowLineNumbers
    [PstuiBlock]$Block
    [PstuiStyle]$LineNumberStyle
    [PstuiStyle]$FocusedStyle
    [scriptblock]$OnChange

    PstuiTextArea() : base() {
        $this.State = [PstuiTextAreaState]::new()
        $this.Focused = $false
        $this.Focusable = $true
        $this.ShowLineNumbers = $false
        $this.Block = $null
        $this.LineNumberStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
        $this.FocusedStyle = [PstuiStyle]::Default()
        $this.OnChange = $null
    }

    [string] GetText() {
        return $this.State.GetText()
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

        $activeStyle = if ($this.Focused) { $this.Style.Patch($this.FocusedStyle) } else { $this.Style }
        $buffer.SetStyle($clipped, $activeStyle)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty()) { return }

        $st = $this.State
        if ($st.Lines.Count -eq 0) { $st.Lines.Add('') }
        $st.CursorRow = [Math]::Clamp($st.CursorRow, 0, $st.Lines.Count - 1)

        $gutterWidth = if ($this.ShowLineNumbers) {
            [Math]::Min($inner.Width, ([string]$st.Lines.Count).Length + 2)
        }
        else { 0 }

        $textX = $inner.X + $gutterWidth
        $textW = [Math]::Max(0, $inner.Width - $gutterWidth)
        if ($textW -le 0) { return }

        # Vertical scroll adjustment
        if ($st.CursorRow -lt $st.ScrollRow) { $st.ScrollRow = $st.CursorRow }
        if ($st.CursorRow -ge ($st.ScrollRow + $inner.Height)) { $st.ScrollRow = $st.CursorRow - $inner.Height + 1 }

        # Horizontal scroll based on cursor grapheme display column
        $curLineGraphemes = [PstuiUnicode]::GetGraphemes($st.Lines[$st.CursorRow])
        $st.CursorCol = [Math]::Clamp($st.CursorCol, 0, $curLineGraphemes.Count)
        $cursorVisualCol = 0
        for ($i = 0; $i -lt $st.CursorCol; $i++) {
            $cursorVisualCol += [Math]::Max(1, [PstuiUnicode]::GetGraphemeWidth($curLineGraphemes[$i]))
        }
        if ($cursorVisualCol -lt $st.ScrollCol) { $st.ScrollCol = $cursorVisualCol }
        if ($cursorVisualCol -ge ($st.ScrollCol + $textW)) { $st.ScrollCol = $cursorVisualCol - $textW + 1 }

        for ($row = 0; $row -lt $inner.Height; $row++) {
            $lineIdx = $st.ScrollRow + $row
            if ($lineIdx -ge $st.Lines.Count) { break }
            $y = $inner.Y + $row

            if ($this.ShowLineNumbers) {
                $numStr = ([string]($lineIdx + 1)).PadLeft($gutterWidth - 2) + ' │'
                $null = $buffer.SetStringN($inner.X, $y, $numStr, $gutterWidth, $activeStyle.Patch($this.LineNumberStyle))
            }

            $graphemes = [PstuiUnicode]::GetGraphemes($st.Lines[$lineIdx])
            $visCol = 0
            $drawX = $textX
            foreach ($g in $graphemes) {
                $gw = [Math]::Max(1, [PstuiUnicode]::GetGraphemeWidth($g))
                if (($visCol + $gw) -le $st.ScrollCol) {
                    $visCol += $gw
                    continue
                }
                if (($drawX - $textX + $gw) -gt $textW) { break }
                $null = $buffer.SetStringN($drawX, $y, $g, $gw, $activeStyle)
                $drawX += $gw
                $visCol += $gw
            }
        }

        if ($this.Focused -and $null -ne $frame) {
            $cx = $textX + [Math]::Max(0, [Math]::Min($textW - 1, $cursorVisualCol - $st.ScrollCol))
            $cy = $inner.Y + ($st.CursorRow - $st.ScrollRow)
            $frame.SetCursorPosition($cx, $cy)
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
                ([PstuiKey]::Enter) { $st.InsertNewline(); $changed = $true }
                ([PstuiKey]::Backspace) { $st.Backspace(); $changed = $true }
                ([PstuiKey]::Delete) { $st.Delete(); $changed = $true }
                ([PstuiKey]::Up) { $st.MoveUp(); return $true }
                ([PstuiKey]::Down) { $st.MoveDown(); return $true }
                ([PstuiKey]::Left) { $st.MoveLeft(); return $true }
                ([PstuiKey]::Right) { $st.MoveRight(); return $true }
                ([PstuiKey]::Home) { $st.CursorCol = 0; return $true }
                ([PstuiKey]::End) { $st.CursorCol = [PstuiUnicode]::GetGraphemes($st.Lines[$st.CursorRow]).Count; return $true }
                ([PstuiKey]::Space) { $st.InsertText(' '); $changed = $true }
                ([PstuiKey]::Character) {
                    if (-not $event.HasCtrl() -and (-not $event.HasAlt()) -and (-not [string]::IsNullOrEmpty($event.Character))) {
                        $st.InsertText($event.Character)
                        $changed = $true
                    }
                }
                default { return $false }
            }
        }

        if ($changed -and $null -ne $this.OnChange) {
            & $this.OnChange $st.GetText() $this $context
        }
        return $changed
    }
}

