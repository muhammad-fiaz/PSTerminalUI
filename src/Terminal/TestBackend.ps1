# Deterministic in-memory TestBackend for unit and integration tests without a live terminal

class PsterminalUiTestBackend : PsterminalUiBackend {
    [PsterminalUiBuffer]$Buffer
    [PsterminalUiBuffer]$Scrollback
    [bool]$CursorVisible
    [PsterminalUiPosition]$CursorPos
    [PsterminalUiPosition]$SavedCursorPos
    [bool]$HasSavedCursor
    [string]$WindowTitle
    [int]$DrawCalls
    [int]$TotalUpdatedCells
    [int]$FlushCalls
    [int]$HideCursorCalls
    [int]$ShowCursorCalls
    [int]$CursorQueryCalls
    [System.Text.StringBuilder]$RecordedAnsi
    [System.Collections.Generic.Queue[object]]$EventQueue

    PsterminalUiTestBackend([int]$width, [int]$height) : base() {
        $this.InitTest($width, $height, $null)
    }

    PsterminalUiTestBackend([int]$width, [int]$height, [PsterminalUiTerminalCapabilities]$capabilities) : base() {
        $this.InitTest($width, $height, $capabilities)
    }

    hidden [void] InitTest([int]$width, [int]$height, [PsterminalUiTerminalCapabilities]$capabilities) {
        $w = [Math]::Max(0, $width)
        $h = [Math]::Max(0, $height)
        $this.Buffer = [PsterminalUiBuffer]::Empty([PsterminalUiRect]::new(0, 0, $w, $h))
        $this.Scrollback = [PsterminalUiBuffer]::Empty([PsterminalUiRect]::new(0, 0, $w, 0))
        $this.CursorVisible = $false
        $this.CursorPos = [PsterminalUiPosition]::new(0, 0)
        $this.SavedCursorPos = [PsterminalUiPosition]::new(0, 0)
        $this.HasSavedCursor = $false
        $this.WindowTitle = ''
        $this.DrawCalls = 0
        $this.TotalUpdatedCells = 0
        $this.FlushCalls = 0
        $this.HideCursorCalls = 0
        $this.ShowCursorCalls = 0
        $this.CursorQueryCalls = 0
        $this.RecordedAnsi = [System.Text.StringBuilder]::new()
        $this.EventQueue = [System.Collections.Generic.Queue[object]]::new()

        if ($null -ne $capabilities) {
            $this.Capabilities = $capabilities
        }
        else {
            $c = [PsterminalUiTerminalCapabilities]::new()
            $c.OperatingSystem = 'Test'
            $c.TerminalProgram = 'PSTerminalUITestBackend'
            $c.Term = 'xterm-256color'
            $c.IsInteractive = $true
            $c.SupportsAnsiVt = $true
            $c.SupportsUnicode = $true
            $c.SupportsAlternateScreen = $true
            $c.SupportsMouse = $true
            $c.SupportsBracketedPaste = $true
            $c.SupportsSynchronizedOutput = $true
            $c.ColorDepth = [PsterminalUiColorDepth]::TrueColor
            $c.DetectedSize = [PsterminalUiSize]::new($w, $h)
            $this.Capabilities = $c
        }
    }

    [void] Initialize([bool]$alternateScreen, [bool]$enableMouse, [bool]$enableBracketedPaste) {
        $this.IsInitialized = $true
        if ($alternateScreen) { $null = $this.RecordedAnsi.Append([PsterminalUiAnsiProtocol]::EnterAltScreen()) }
        if ($enableMouse) { $null = $this.RecordedAnsi.Append([PsterminalUiAnsiProtocol]::EnableMouse()) }
        if ($enableBracketedPaste) { $null = $this.RecordedAnsi.Append([PsterminalUiAnsiProtocol]::EnableBracketedPaste()) }
    }

    [void] Restore() {
        $this.IsInitialized = $false
        $this.CursorVisible = $true
        $null = $this.RecordedAnsi.Append([PsterminalUiAnsiProtocol]::ResetSgr()).Append([PsterminalUiAnsiProtocol]::LeaveAltScreen()).Append([PsterminalUiAnsiProtocol]::ShowCursor())
    }

    [void] Draw([System.Collections.Generic.List[PsterminalUiDiffUpdate]]$updates) {
        $this.DrawCalls++
        if ($null -eq $updates -or $updates.Count -eq 0) { return }
        $this.TotalUpdatedCells += $updates.Count
        $batch = [PsterminalUiAnsiProtocol]::RenderDiffBatch($updates, $this.Capabilities)
        $null = $this.RecordedAnsi.Append($batch)

        foreach ($u in $updates) {
            $target = $this.Buffer.TryGetCell($u.X, $u.Y)
            if ($null -ne $target) {
                $target.CopyFrom($u.Cell)
            }
        }
    }

    [void] Flush() {
        $this.FlushCalls++
    }

    [void] ClearRegion([PsterminalUiClearType]$clearType) {
        $w = $this.Buffer.Area.Width
        $h = $this.Buffer.Area.Height
        switch ($clearType) {
            ([PsterminalUiClearType]::All) { $this.Buffer.Reset() }
            ([PsterminalUiClearType]::AfterCursor) {
                for ($y = $this.CursorPos.Y; $y -lt $h; $y++) {
                    $startX = if ($y -eq $this.CursorPos.Y) { $this.CursorPos.X } else { 0 }
                    for ($x = $startX; $x -lt $w; $x++) {
                        $c = $this.Buffer.TryGetCell($x, $y)
                        if ($null -ne $c) { $c.Reset() }
                    }
                }
            }
            ([PsterminalUiClearType]::BeforeCursor) {
                for ($y = 0; $y -le [Math]::Min($this.CursorPos.Y, $h - 1); $y++) {
                    $endX = if ($y -eq $this.CursorPos.Y) { [Math]::Min($this.CursorPos.X + 1, $w) } else { $w }
                    for ($x = 0; $x -lt $endX; $x++) {
                        $c = $this.Buffer.TryGetCell($x, $y)
                        if ($null -ne $c) { $c.Reset() }
                    }
                }
            }
            ([PsterminalUiClearType]::CurrentLine) {
                for ($x = 0; $x -lt $w; $x++) {
                    $c = $this.Buffer.TryGetCell($x, $this.CursorPos.Y)
                    if ($null -ne $c) { $c.Reset() }
                }
            }
            ([PsterminalUiClearType]::UntilNewLine) {
                for ($x = $this.CursorPos.X; $x -lt $w; $x++) {
                    $c = $this.Buffer.TryGetCell($x, $this.CursorPos.Y)
                    if ($null -ne $c) { $c.Reset() }
                }
            }
        }
        $null = $this.RecordedAnsi.Append([PsterminalUiAnsiProtocol]::ClearRegion($clearType))
    }

    [void] HideCursor() {
        $this.CursorVisible = $false
        $this.HideCursorCalls++
    }

    [void] ShowCursor() {
        $this.CursorVisible = $true
        $this.ShowCursorCalls++
    }

    [PsterminalUiPosition] GetCursorPosition() {
        $this.CursorQueryCalls++
        return $this.CursorPos
    }

    [void] SetCursorPosition([int]$x, [int]$y) {
        $this.CursorPos = [PsterminalUiPosition]::new($x, $y)
    }

    [bool] SaveCursorPosition() {
        $this.SavedCursorPos = $this.CursorPos
        $this.HasSavedCursor = $true
        return $true
    }

    [void] RestoreCursorPosition() {
        if ($this.HasSavedCursor) {
            $this.CursorPos = $this.SavedCursorPos
        }
    }

    [void] AppendLines([int]$count) {
        if ($count -le 0) { return }
        $w = $this.Buffer.Area.Width
        $h = $this.Buffer.Area.Height
        $curY = $this.CursorPos.Y
        $overflow = [Math]::Max(0, ($curY + $count) - ($h - 1))
        if ($overflow -gt 0 -and $h -gt 0) {
            # Scroll top rows into scrollback
            $scrollLines = [Math]::Min($overflow, $h)
            $oldSbH = $this.Scrollback.Area.Height
            $newSb = [PsterminalUiBuffer]::Empty([PsterminalUiRect]::new(0, 0, $w, $oldSbH + $scrollLines))
            for ($y = 0; $y -lt $oldSbH; $y++) {
                for ($x = 0; $x -lt $w; $x++) {
                    $newSb.GetCell($x, $y).CopyFrom($this.Scrollback.GetCell($x, $y))
                }
            }
            for ($y = 0; $y -lt $scrollLines; $y++) {
                for ($x = 0; $x -lt $w; $x++) {
                    $newSb.GetCell($x, $oldSbH + $y).CopyFrom($this.Buffer.GetCell($x, $y))
                }
            }
            $this.Scrollback = $newSb

            # Shift remaining main buffer lines up
            for ($y = 0; $y -lt ($h - $scrollLines); $y++) {
                for ($x = 0; $x -lt $w; $x++) {
                    $this.Buffer.GetCell($x, $y).CopyFrom($this.Buffer.GetCell($x, $y + $scrollLines))
                }
            }
            for ($y = ($h - $scrollLines); $y -lt $h; $y++) {
                for ($x = 0; $x -lt $w; $x++) {
                    $this.Buffer.GetCell($x, $y).Reset()
                }
            }
        }
        $this.CursorPos = [PsterminalUiPosition]::new(0, [Math]::Min([Math]::Max(0, $h - 1), $curY + $count))
    }

    [void] SetTitle([string]$title) {
        $this.WindowTitle = $title
    }

    [PsterminalUiSize] GetSize() {
        return $this.Buffer.Area.AsSize()
    }

    [void] Resize([int]$width, [int]$height) {
        $w = [Math]::Max(0, $width)
        $h = [Math]::Max(0, $height)
        $this.Buffer.Resize([PsterminalUiRect]::new(0, 0, $w, $h))
        $this.Scrollback.Resize([PsterminalUiRect]::new(0, 0, $w, $this.Scrollback.Area.Height))
        $this.Capabilities.DetectedSize = [PsterminalUiSize]::new($w, $h)
        $this.EnqueueEvent([PsterminalUiResizeEvent]::new($w, $h))
    }

    [void] EnqueueEvent([object]$event) {
        if ($null -ne $event) {
            $this.EventQueue.Enqueue($event)
        }
    }

    [void] EnqueueVtInput([string]$vtText) {
        if ([string]::IsNullOrEmpty($vtText)) { return }
        $parser = [PsterminalUiVtInputParser]::new()
        $events = $parser.Parse($vtText)
        foreach ($ev in $events) {
            $this.EventQueue.Enqueue($ev)
        }
    }

    [object] PollEvent([int]$timeoutMs) {
        if ($this.EventQueue.Count -gt 0) {
            return $this.EventQueue.Dequeue()
        }
        return $null
    }

    [string[]] GetLines() {
        return $this.Buffer.ExportLines()
    }

    [string] GetScreenText() {
        return $this.Buffer.ToString()
    }
}
