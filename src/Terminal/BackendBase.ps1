# Backend abstraction and double-buffered Terminal rendering surface

class PstuiBackend {
    [PstuiTerminalCapabilities]$Capabilities
    [bool]$IsInitialized

    PstuiBackend() {
        $this.Capabilities = [PstuiTerminalCapabilities]::new()
        $this.IsInitialized = $false
    }

    [void] Initialize([bool]$alternateScreen, [bool]$enableMouse, [bool]$enableBracketedPaste) {
        $this.IsInitialized = $true
    }

    [void] Restore() {
        $this.IsInitialized = $false
    }

    [void] Draw([System.Collections.Generic.List[PstuiDiffUpdate]]$updates) {
        throw [System.NotImplementedException]::new('Backend must override Draw(updates).')
    }

    [void] Flush() {}

    [void] Clear() {
        $this.ClearRegion([PstuiClearType]::All)
    }

    [void] ClearRegion([PstuiClearType]$clearType) {
        throw [System.NotImplementedException]::new('Backend must override ClearRegion(clearType).')
    }

    [void] HideCursor() {}
    [void] ShowCursor() {}

    [PstuiPosition] GetCursorPosition() {
        return [PstuiPosition]::new(0, 0)
    }

    [void] SetCursorPosition([int]$x, [int]$y) {}

    [bool] SaveCursorPosition() {
        return $false
    }

    [void] RestoreCursorPosition() {}

    [void] AppendLines([int]$count) {}

    [void] SetTitle([string]$title) {}

    [PstuiSize] GetSize() {
        return [PstuiSize]::new(80, 24)
    }

    [PstuiTerminalCapabilities] GetCapabilities() {
        return $this.Capabilities
    }

    [object] PollEvent([int]$timeoutMs) {
        return $null
    }
}

class PstuiTerminal {
    [PstuiBackend]$Backend
    [PstuiBuffer[]]$Buffers
    [int]$CurrentIndex
    [PstuiViewportMode]$ViewportMode
    [int]$InlineHeight
    [PstuiRect]$ViewportArea
    [PstuiRect]$LastKnownArea
    [PstuiPosition]$LastKnownCursorPos
    [Nullable[bool]]$CursorVisible
    [long]$FrameCount
    [PstuiTheme]$Theme

    PstuiTerminal([PstuiBackend]$backend) {
        $this.InitInternal($backend, [PstuiViewportMode]::Fullscreen, 0, [PstuiRect]::Zero(), $null)
    }

    PstuiTerminal([PstuiBackend]$backend, [PstuiViewportMode]$viewportMode, [int]$inlineHeight, [PstuiRect]$fixedArea) {
        $this.InitInternal($backend, $viewportMode, $inlineHeight, $fixedArea, $null)
    }

    hidden [void] InitInternal(
        [PstuiBackend]$backend,
        [PstuiViewportMode]$viewportMode,
        [int]$inlineHeight,
        [PstuiRect]$fixedArea,
        [PstuiTheme]$theme
    ) {
        if ($null -eq $backend) {
            throw [System.ArgumentNullException]::new('backend')
        }
        $this.Backend = $backend
        $this.ViewportMode = $viewportMode
        $this.InlineHeight = [Math]::Max(1, $inlineHeight)
        $this.Theme = if ($null -ne $theme) { $theme } else { $script:PSTUICurrentTheme }
        $this.CurrentIndex = 0
        $this.CursorVisible = $null
        $this.FrameCount = 0

        $size = $backend.GetSize()
        $fullArea = [PstuiRect]::FromSize($size)

        switch ($viewportMode) {
            ([PstuiViewportMode]::Fullscreen) {
                $this.LastKnownArea = $fullArea
                $this.ViewportArea = $fullArea
                $this.LastKnownCursorPos = [PstuiPosition]::new(0, 0)
            }
            ([PstuiViewportMode]::Fixed) {
                $fa = if ($null -ne $fixedArea) { $fixedArea } else { $fullArea }
                $this.LastKnownArea = $fa
                $this.ViewportArea = $fa
                $this.LastKnownCursorPos = $fa.AsPosition()
            }
            ([PstuiViewportMode]::Inline) {
                $this.LastKnownArea = $fullArea
                $res = $this.ComputeInlineArea($size, 0)
                $this.ViewportArea = $res.Area
                $this.LastKnownCursorPos = $res.CursorPos
            }
        }

        $this.Buffers = @(
            [PstuiBuffer]::Empty($this.ViewportArea),
            [PstuiBuffer]::Empty($this.ViewportArea)
        )
    }

    hidden [hashtable] ComputeInlineArea([PstuiSize]$size, [int]$offsetInPrev) {
        $pos = $this.Backend.GetCursorPosition()
        $row = $pos.Y
        $maxHeight = [Math]::Min($size.Height, $this.InlineHeight)
        $linesAfter = [Math]::Max(0, $this.InlineHeight - $offsetInPrev - 1)
        if ($linesAfter -gt 0) {
            $this.Backend.AppendLines($linesAfter)
        }
        $available = [Math]::Max(0, $size.Height - $row - 1)
        $missing = [Math]::Max(0, $linesAfter - $available)
        if ($missing -gt 0) {
            $row = [Math]::Max(0, $row - $missing)
        }
        $row = [Math]::Max(0, $row - $offsetInPrev)
        return @{
            Area      = [PstuiRect]::new(0, $row, $size.Width, $maxHeight)
            CursorPos = $pos
        }
    }

    [PstuiBuffer] CurrentBuffer() {
        return $this.Buffers[$this.CurrentIndex]
    }

    [PstuiBuffer] PreviousBuffer() {
        return $this.Buffers[1 - $this.CurrentIndex]
    }

    [PstuiFrame] GetFrame() {
        return [PstuiFrame]::new(
            $this.ViewportArea,
            $this.CurrentBuffer(),
            $this.FrameCount,
            $this.Theme,
            $this.Backend.GetCapabilities()
        )
    }

    [void] Flush() {
        $prev = $this.PreviousBuffer()
        $curr = $this.CurrentBuffer()
        $updates = $prev.Diff($curr)
        if ($updates.Count -gt 0) {
            $last = $updates[$updates.Count - 1]
            $this.LastKnownCursorPos = [PstuiPosition]::new($last.X, $last.Y)
        }
        $this.Backend.Draw($updates)
    }

    [void] SwapBuffers() {
        $this.Buffers[1 - $this.CurrentIndex].Reset()
        $this.CurrentIndex = 1 - $this.CurrentIndex
    }

    [void] Clear() {
        if ($this.ViewportMode -eq [PstuiViewportMode]::Fullscreen) {
            $this.ClearViewport()
            return
        }
        if ($this.Backend.SaveCursorPosition()) {
            $this.ClearViewport()
            $this.Backend.RestoreCursorPosition()
        }
        else {
            $orig = $this.Backend.GetCursorPosition()
            $this.ClearViewport()
            $this.Backend.SetCursorPosition($orig.X, $orig.Y)
        }
    }

    hidden [void] ClearViewport() {
        switch ($this.ViewportMode) {
            ([PstuiViewportMode]::Fullscreen) {
                $this.Backend.ClearRegion([PstuiClearType]::All)
            }
            ([PstuiViewportMode]::Inline) {
                $this.Backend.SetCursorPosition($this.ViewportArea.X, $this.ViewportArea.Y)
                $this.Backend.ClearRegion([PstuiClearType]::AfterCursor)
            }
            ([PstuiViewportMode]::Fixed) {
                if (-not $this.ViewportArea.IsEmpty()) {
                    $emptyCell = [PstuiCell]::new()
                    $updates = [System.Collections.Generic.List[PstuiDiffUpdate]]::new([int]$this.ViewportArea.Area())
                    for ($y = $this.ViewportArea.Top(); $y -lt $this.ViewportArea.Bottom(); $y++) {
                        for ($x = $this.ViewportArea.Left(); $x -lt $this.ViewportArea.Right(); $x++) {
                            $updates.Add([PstuiDiffUpdate]::new($x, $y, $emptyCell))
                        }
                    }
                    $this.Backend.Draw($updates)
                }
            }
        }
        $this.PreviousBuffer().Reset()
    }

    [void] Resize([PstuiRect]$area) {
        if ($null -eq $area) { return }
        $nextArea = $area
        $restoreCursor = $null

        if ($this.ViewportMode -eq [PstuiViewportMode]::Inline) {
            $offsetInPrev = [Math]::Max(0, $this.LastKnownCursorPos.Y - $this.ViewportArea.Top())
            $res = $this.ComputeInlineArea($area.AsSize(), $offsetInPrev)
            $nextArea = $res.Area
            $restoreCursor = $res.CursorPos
        }

        if ($nextArea.Width -lt $this.ViewportArea.Width) {
            if ($this.ViewportMode -eq [PstuiViewportMode]::Fullscreen) {
                $nextArea = [PstuiRect]::new($nextArea.X, 0, $nextArea.Width, $nextArea.Height)
            }
            elseif ($this.ViewportMode -eq [PstuiViewportMode]::Fixed) {
                $nextArea = [PstuiRect]::new($nextArea.X, 0, $nextArea.Width, $nextArea.Height)
                $this.Backend.ClearRegion([PstuiClearType]::All)
            }
        }

        $this.Buffers[0].Resize($nextArea)
        $this.Buffers[1].Resize($nextArea)
        $this.ViewportArea = $nextArea
        $this.ClearViewport()

        if ($null -ne $restoreCursor) {
            $this.Backend.SetCursorPosition($restoreCursor.X, $restoreCursor.Y)
        }
        $this.LastKnownArea = $area
    }

    [void] Autoresize() {
        if ($this.ViewportMode -eq [PstuiViewportMode]::Fullscreen -or $this.ViewportMode -eq [PstuiViewportMode]::Inline) {
            $currentArea = [PstuiRect]::FromSize($this.Backend.GetSize())
            if (-not $currentArea.Equals($this.LastKnownArea)) {
                $this.Resize($currentArea)
            }
        }
    }

    [PstuiCompletedFrame] Draw([scriptblock]$renderCallback) {
        if ($null -eq $renderCallback) {
            throw [System.ArgumentNullException]::new('renderCallback')
        }

        $this.Autoresize()
        $frame = $this.GetFrame()
        & $renderCallback $frame

        $this.Flush()

        if ($frame.HasCursorPosition) {
            if ($this.CursorVisible -ne $true) {
                $this.Backend.ShowCursor()
                $this.CursorVisible = $true
            }
            $this.Backend.SetCursorPosition($frame.CursorPosition.X, $frame.CursorPosition.Y)
        }
        elseif ($this.CursorVisible -ne $false) {
            $this.Backend.HideCursor()
            $this.CursorVisible = $false
        }

        $completedBuf = $this.CurrentBuffer()
        $this.SwapBuffers()
        $this.Backend.Flush()
        $this.FrameCount++

        return [PstuiCompletedFrame]::new($completedBuf, $this.ViewportArea, $this.FrameCount)
    }

    [void] HideCursor() {
        $this.Backend.HideCursor()
        $this.CursorVisible = $false
    }

    [void] ShowCursor() {
        $this.Backend.ShowCursor()
        $this.CursorVisible = $true
    }
}
