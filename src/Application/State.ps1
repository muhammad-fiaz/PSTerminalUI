# Stateful widget state containers and notification queue

class PsterminalUiListState {
    [Nullable[int]]$Selected
    [int]$Offset

    PsterminalUiListState() {
        $this.Selected = $null
        $this.Offset = 0
    }

    [void] Select([Nullable[int]]$index) {
        $this.Selected = $index
        if ($null -eq $index) { $this.Offset = 0 }
    }

    [void] SelectNext([int]$itemCount) {
        if ($itemCount -le 0) { $this.Selected = $null; return }
        if ($null -eq $this.Selected) { $this.Selected = 0 }
        else { $this.Selected = [Math]::Min($itemCount - 1, $this.Selected + 1) }
    }

    [void] SelectPrevious([int]$itemCount) {
        if ($itemCount -le 0) { $this.Selected = $null; return }
        if ($null -eq $this.Selected) { $this.Selected = 0 }
        else { $this.Selected = [Math]::Max(0, $this.Selected - 1) }
    }

    [void] SelectFirst([int]$itemCount) {
        $this.Selected = if ($itemCount -gt 0) { 0 } else { $null }
    }

    [void] SelectLast([int]$itemCount) {
        $this.Selected = if ($itemCount -gt 0) { $itemCount - 1 } else { $null }
    }
}

class PsterminalUiTableState {
    [Nullable[int]]$SelectedRow
    [Nullable[int]]$SelectedColumn
    [int]$Offset

    PsterminalUiTableState() {
        $this.SelectedRow = $null
        $this.SelectedColumn = $null
        $this.Offset = 0
    }

    [void] Select([Nullable[int]]$row) {
        $this.SelectedRow = $row
        if ($null -eq $row) { $this.Offset = 0 }
    }

    [void] SelectCell([Nullable[int]]$row, [Nullable[int]]$col) {
        $this.SelectedRow = $row
        $this.SelectedColumn = $col
    }

    [void] SelectNextRow([int]$rowCount) {
        if ($rowCount -le 0) { $this.SelectedRow = $null; return }
        if ($null -eq $this.SelectedRow) { $this.SelectedRow = 0 }
        else { $this.SelectedRow = [Math]::Min($rowCount - 1, $this.SelectedRow + 1) }
    }

    [void] SelectPreviousRow([int]$rowCount) {
        if ($rowCount -le 0) { $this.SelectedRow = $null; return }
        if ($null -eq $this.SelectedRow) { $this.SelectedRow = 0 }
        else { $this.SelectedRow = [Math]::Max(0, $this.SelectedRow - 1) }
    }
}

class PsterminalUiScrollbarState {
    [int]$ContentLength
    [int]$Position
    [int]$ViewportContentLength

    PsterminalUiScrollbarState() {
        $this.ContentLength = 0
        $this.Position = 0
        $this.ViewportContentLength = 0
    }

    PsterminalUiScrollbarState([int]$contentLength) {
        $this.ContentLength = [Math]::Max(0, $contentLength)
        $this.Position = 0
        $this.ViewportContentLength = 0
    }

    [int] MaxPosition() {
        if ($this.ViewportContentLength -gt 0) {
            return [Math]::Max(0, $this.ContentLength - $this.ViewportContentLength)
        }
        return [Math]::Max(0, $this.ContentLength - 1)
    }

    [void] Next() {
        $this.Position = [Math]::Min($this.MaxPosition(), $this.Position + 1)
    }

    [void] Previous() {
        $this.Position = [Math]::Max(0, $this.Position - 1)
    }

    [void] First() {
        $this.Position = 0
    }

    [void] Last() {
        $this.Position = $this.MaxPosition()
    }
}

class PsterminalUiTextInputState {
    [string]$Text
    [int]$CursorIndex
    [int]$ScrollOffset
    [string]$ValidationError

    PsterminalUiTextInputState() {
        $this.Text = ''
        $this.CursorIndex = 0
        $this.ScrollOffset = 0
        $this.ValidationError = ''
    }

    PsterminalUiTextInputState([string]$initialText) {
        $this.Text = if ($null -eq $initialText) { '' } else { $initialText }
        $graphemes = [PsterminalUiUnicode]::GetGraphemes($this.Text)
        $this.CursorIndex = $graphemes.Count
        $this.ScrollOffset = 0
        $this.ValidationError = ''
    }

    [void] InsertText([string]$value) {
        if ([string]::IsNullOrEmpty($value)) { return }
        $clean = $value -replace "(`r`n|`n|`r)", ''
        if ($clean.Length -eq 0) { return }
        $graphemes = [PsterminalUiUnicode]::GetGraphemes($this.Text)
        $added = [PsterminalUiUnicode]::GetGraphemes($clean)
        $idx = [Math]::Clamp($this.CursorIndex, 0, $graphemes.Count)
        $graphemes.InsertRange($idx, $added)
        $this.Text = [string]::Concat($graphemes)
        $this.CursorIndex = $idx + $added.Count
    }

    [void] Backspace() {
        if ($this.CursorIndex -le 0) { return }
        $graphemes = [PsterminalUiUnicode]::GetGraphemes($this.Text)
        $idx = [Math]::Clamp($this.CursorIndex, 0, $graphemes.Count)
        if ($idx -gt 0) {
            $graphemes.RemoveAt($idx - 1)
            $this.Text = [string]::Concat($graphemes)
            $this.CursorIndex = $idx - 1
        }
    }

    [void] Delete() {
        $graphemes = [PsterminalUiUnicode]::GetGraphemes($this.Text)
        $idx = [Math]::Clamp($this.CursorIndex, 0, $graphemes.Count)
        if ($idx -lt $graphemes.Count) {
            $graphemes.RemoveAt($idx)
            $this.Text = [string]::Concat($graphemes)
        }
    }

    [void] MoveLeft() {
        $this.CursorIndex = [Math]::Max(0, $this.CursorIndex - 1)
    }

    [void] MoveRight() {
        $count = [PsterminalUiUnicode]::GetGraphemes($this.Text).Count
        $this.CursorIndex = [Math]::Min($count, $this.CursorIndex + 1)
    }

    [void] MoveHome() {
        $this.CursorIndex = 0
    }

    [void] MoveEnd() {
        $this.CursorIndex = [PsterminalUiUnicode]::GetGraphemes($this.Text).Count
    }
}

class PsterminalUiTextAreaState {
    [System.Collections.Generic.List[string]]$Lines
    [int]$CursorRow
    [int]$CursorCol
    [int]$ScrollRow
    [int]$ScrollCol

    PsterminalUiTextAreaState() {
        $this.Lines = [System.Collections.Generic.List[string]]::new()
        $this.Lines.Add('')
        $this.CursorRow = 0
        $this.CursorCol = 0
        $this.ScrollRow = 0
        $this.ScrollCol = 0
    }

    PsterminalUiTextAreaState([string]$initialText) {
        $this.Lines = [System.Collections.Generic.List[string]]::new()
        if ([string]::IsNullOrEmpty($initialText)) {
            $this.Lines.Add('')
        }
        else {
            foreach ($line in ($initialText.Replace("`r`n", "`n").Split([char]"`n"))) {
                $this.Lines.Add($line)
            }
        }
        $this.CursorRow = 0
        $this.CursorCol = 0
        $this.ScrollRow = 0
        $this.ScrollCol = 0
    }

    [string] GetText() {
        return ($this.Lines -join "`n")
    }

    [void] InsertText([string]$value) {
        if ([string]::IsNullOrEmpty($value)) { return }
        $normalized = $value.Replace("`r`n", "`n").Replace("`r", "`n")
        $parts = $normalized.Split([char]"`n")
        for ($p = 0; $p -lt $parts.Length; $p++) {
            $g = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow])
            $col = [Math]::Clamp($this.CursorCol, 0, $g.Count)
            $added = [PsterminalUiUnicode]::GetGraphemes($parts[$p])
            $g.InsertRange($col, $added)
            $this.Lines[$this.CursorRow] = [string]::Concat($g)
            $this.CursorCol = $col + $added.Count
            if ($p -lt ($parts.Length - 1)) {
                $this.InsertNewline()
            }
        }
    }

    [void] InsertNewline() {
        $g = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow])
        $col = [Math]::Clamp($this.CursorCol, 0, $g.Count)
        $before = [string]::Concat($g.GetRange(0, $col))
        $after = [string]::Concat($g.GetRange($col, $g.Count - $col))
        $this.Lines[$this.CursorRow] = $before
        $this.Lines.Insert($this.CursorRow + 1, $after)
        $this.CursorRow++
        $this.CursorCol = 0
    }

    [void] Backspace() {
        if ($this.CursorCol -gt 0) {
            $g = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow])
            $col = [Math]::Clamp($this.CursorCol, 0, $g.Count)
            $g.RemoveAt($col - 1)
            $this.Lines[$this.CursorRow] = [string]::Concat($g)
            $this.CursorCol = $col - 1
        }
        elseif ($this.CursorRow -gt 0) {
            $prevLine = $this.Lines[$this.CursorRow - 1]
            $prevCount = [PsterminalUiUnicode]::GetGraphemes($prevLine).Count
            $this.Lines[$this.CursorRow - 1] = $prevLine + $this.Lines[$this.CursorRow]
            $this.Lines.RemoveAt($this.CursorRow)
            $this.CursorRow--
            $this.CursorCol = $prevCount
        }
    }

    [void] Delete() {
        $g = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow])
        $col = [Math]::Clamp($this.CursorCol, 0, $g.Count)
        if ($col -lt $g.Count) {
            $g.RemoveAt($col)
            $this.Lines[$this.CursorRow] = [string]::Concat($g)
        }
        elseif ($this.CursorRow -lt ($this.Lines.Count - 1)) {
            $this.Lines[$this.CursorRow] = $this.Lines[$this.CursorRow] + $this.Lines[$this.CursorRow + 1]
            $this.Lines.RemoveAt($this.CursorRow + 1)
        }
    }

    [void] MoveUp() {
        if ($this.CursorRow -gt 0) {
            $this.CursorRow--
            $maxC = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow]).Count
            $this.CursorCol = [Math]::Min($this.CursorCol, $maxC)
        }
    }

    [void] MoveDown() {
        if ($this.CursorRow -lt ($this.Lines.Count - 1)) {
            $this.CursorRow++
            $maxC = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow]).Count
            $this.CursorCol = [Math]::Min($this.CursorCol, $maxC)
        }
    }

    [void] MoveLeft() {
        if ($this.CursorCol -gt 0) {
            $this.CursorCol--
        }
        elseif ($this.CursorRow -gt 0) {
            $this.CursorRow--
            $this.CursorCol = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow]).Count
        }
    }

    [void] MoveRight() {
        $maxC = [PsterminalUiUnicode]::GetGraphemes($this.Lines[$this.CursorRow]).Count
        if ($this.CursorCol -lt $maxC) {
            $this.CursorCol++
        }
        elseif ($this.CursorRow -lt ($this.Lines.Count - 1)) {
            $this.CursorRow++
            $this.CursorCol = 0
        }
    }
}

class PsterminalUiDropdownState {
    [bool]$IsOpen
    [int]$SelectedIndex
    [int]$HighlightedIndex
    [int]$Offset

    PsterminalUiDropdownState() {
        $this.IsOpen = $false
        $this.SelectedIndex = 0
        $this.HighlightedIndex = 0
        $this.Offset = 0
    }
}

class PsterminalUiViewportState {
    [int]$OffsetX
    [int]$OffsetY

    PsterminalUiViewportState() {
        $this.OffsetX = 0
        $this.OffsetY = 0
    }

    [void] ScrollBy([int]$dx, [int]$dy, [int]$maxX, [int]$maxY) {
        $this.OffsetX = [Math]::Clamp($this.OffsetX + $dx, 0, [Math]::Max(0, $maxX))
        $this.OffsetY = [Math]::Clamp($this.OffsetY + $dy, 0, [Math]::Max(0, $maxY))
    }
}

class PsterminalUiNotificationItem {
    [string]$Title
    [string]$Message
    [PsterminalUiStatusLevel]$Level
    [System.DateTimeOffset]$CreatedAt
    [double]$DurationSeconds

    PsterminalUiNotificationItem([string]$title, [string]$message, [PsterminalUiStatusLevel]$level, [double]$durationSeconds) {
        $this.Title = $title
        $this.Message = $message
        $this.Level = $level
        $this.CreatedAt = [System.DateTimeOffset]::UtcNow
        $this.DurationSeconds = $durationSeconds
    }

    [bool] IsExpired([System.DateTimeOffset]$now) {
        if ($this.DurationSeconds -le 0) { return $false }
        return ($now - $this.CreatedAt).TotalSeconds -ge $this.DurationSeconds
    }
}
