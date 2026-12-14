# Multi-line TextArea editor widget

class PsterminalUiTextArea : PsterminalUiWidget {
    [PsterminalUiTextAreaState]$State
    [bool]$Focused
    [bool]$ShowLineNumbers
    [PsterminalUiBlock]$Block
    [PsterminalUiStyle]$LineNumberStyle
    [PsterminalUiStyle]$FocusedStyle
    [scriptblock]$OnChange

    PsterminalUiTextArea() : base() {
        $this.State = [PsterminalUiTextAreaState]::new()
        $this.Focused = $false
        $this.Focusable = $true
        $this.ShowLineNumbers = $false
        $this.Block = $null
        $this.LineNumberStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.FocusedStyle = [PsterminalUiStyle]::Default()
        $this.OnChange = $null
    }

    [string] GetText() {
        return $this.State.GetText()
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $this.RenderInternal($area, $buffer, $null)
    }

    [void] RenderInFrame([PsterminalUiRect]$area, [PsterminalUiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderInternal($area, $frame.Buffer, $frame)
    }

    hidden [void] RenderInternal([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [PsterminalUiFrame]$frame) {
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
        $curLineGraphemes = [PsterminalUiUnicode]::GetGraphemes($st.Lines[$st.CursorRow])
        $st.CursorCol = [Math]::Clamp($st.CursorCol, 0, $curLineGraphemes.Count)
        $cursorVisualCol = 0
        for ($i = 0; $i -lt $st.CursorCol; $i++) {
            $cursorVisualCol += [Math]::Max(1, [PsterminalUiUnicode]::GetGraphemeWidth($curLineGraphemes[$i]))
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

            $graphemes = [PsterminalUiUnicode]::GetGraphemes($st.Lines[$lineIdx])
            $visCol = 0
            $drawX = $textX
            foreach ($g in $graphemes) {
                $gw = [Math]::Max(1, [PsterminalUiUnicode]::GetGraphemeWidth($g))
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
                ([PsterminalUiKey]::Enter) { $st.InsertNewline(); $changed = $true }
                ([PsterminalUiKey]::Backspace) { $st.Backspace(); $changed = $true }
                ([PsterminalUiKey]::Delete) { $st.Delete(); $changed = $true }
                ([PsterminalUiKey]::Up) { $st.MoveUp(); return $true }
                ([PsterminalUiKey]::Down) { $st.MoveDown(); return $true }
                ([PsterminalUiKey]::Left) { $st.MoveLeft(); return $true }
                ([PsterminalUiKey]::Right) { $st.MoveRight(); return $true }
                ([PsterminalUiKey]::Home) { $st.CursorCol = 0; return $true }
                ([PsterminalUiKey]::End) { $st.CursorCol = [PsterminalUiUnicode]::GetGraphemes($st.Lines[$st.CursorRow]).Count; return $true }
                ([PsterminalUiKey]::Space) { $st.InsertText(' '); $changed = $true }
                ([PsterminalUiKey]::Character) {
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

