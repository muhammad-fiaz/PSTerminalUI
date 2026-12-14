# Backend abstraction and double-buffered Terminal rendering surface

class PsterminalUiBackend {
    [PsterminalUiTerminalCapabilities]$Capabilities
    [bool]$IsInitialized

    PsterminalUiBackend() {
        $this.Capabilities = [PsterminalUiTerminalCapabilities]::new()
        $this.IsInitialized = $false
    }

    [void] Initialize([bool]$alternateScreen, [bool]$enableMouse, [bool]$enableBracketedPaste) {
        $this.IsInitialized = $true
    }

    [void] Restore() {
        $this.IsInitialized = $false
    }

    [void] Draw([System.Collections.Generic.List[PsterminalUiDiffUpdate]]$updates) {
        throw [System.NotImplementedException]::new('Backend must override Draw(updates).')
    }

    [void] Flush() {}

    [void] Clear() {
        $this.ClearRegion([PsterminalUiClearType]::All)
    }

    [void] ClearRegion([PsterminalUiClearType]$clearType) {
        throw [System.NotImplementedException]::new('Backend must override ClearRegion(clearType).')
    }

    [void] HideCursor() {}
    [void] ShowCursor() {}

    [PsterminalUiPosition] GetCursorPosition() {
        return [PsterminalUiPosition]::new(0, 0)
    }

    [void] SetCursorPosition([int]$x, [int]$y) {}

    [bool] SaveCursorPosition() {
        return $false
    }

    [void] RestoreCursorPosition() {}

    [void] AppendLines([int]$count) {}

    [void] SetTitle([string]$title) {}

    [PsterminalUiSize] GetSize() {
        return [PsterminalUiSize]::new(80, 24)
    }

    [PsterminalUiTerminalCapabilities] GetCapabilities() {
        return $this.Capabilities
    }

    [object] PollEvent([int]$timeoutMs) {
        return $null
    }
}

class PsterminalUiTerminal {
    [PsterminalUiBackend]$Backend
    [PsterminalUiBuffer[]]$Buffers
    [int]$CurrentIndex
    [PsterminalUiViewportMode]$ViewportMode
    [int]$InlineHeight
    [PsterminalUiRect]$ViewportArea
    [PsterminalUiRect]$LastKnownArea
    [PsterminalUiPosition]$LastKnownCursorPos
    [Nullable[bool]]$CursorVisible
    [long]$FrameCount
    [PsterminalUiTheme]$Theme

    PsterminalUiTerminal([PsterminalUiBackend]$backend) {
        $this.InitInternal($backend, [PsterminalUiViewportMode]::Fullscreen, 0, [PsterminalUiRect]::Zero(), $null)
    }

    PsterminalUiTerminal([PsterminalUiBackend]$backend, [PsterminalUiViewportMode]$viewportMode, [int]$inlineHeight, [PsterminalUiRect]$fixedArea) {
        $this.InitInternal($backend, $viewportMode, $inlineHeight, $fixedArea, $null)
    }

    hidden [void] InitInternal(
        [PsterminalUiBackend]$backend,
        [PsterminalUiViewportMode]$viewportMode,
        [int]$inlineHeight,
        [PsterminalUiRect]$fixedArea,
        [PsterminalUiTheme]$theme
    ) {
        if ($null -eq $backend) {
            throw [System.ArgumentNullException]::new('backend')
        }
        $this.Backend = $backend
        $this.ViewportMode = $viewportMode
        $this.InlineHeight = [Math]::Max(1, $inlineHeight)
        $this.Theme = if ($null -ne $theme) { $theme } else { $script:PSTerminalUICurrentTheme }
        $this.CurrentIndex = 0
        $this.CursorVisible = $null
        $this.FrameCount = 0

        $size = $backend.GetSize()
        $fullArea = [PsterminalUiRect]::FromSize($size)

        switch ($viewportMode) {
            ([PsterminalUiViewportMode]::Fullscreen) {
                $this.LastKnownArea = $fullArea
                $this.ViewportArea = $fullArea
                $this.LastKnownCursorPos = [PsterminalUiPosition]::new(0, 0)
            }
            ([PsterminalUiViewportMode]::Fixed) {
                $fa = if ($null -ne $fixedArea) { $fixedArea } else { $fullArea }
                $this.LastKnownArea = $fa
                $this.ViewportArea = $fa
                $this.LastKnownCursorPos = $fa.AsPosition()
            }
            ([PsterminalUiViewportMode]::Inline) {
                $this.LastKnownArea = $fullArea
                $res = $this.ComputeInlineArea($size, 0)
                $this.ViewportArea = $res.Area
                $this.LastKnownCursorPos = $res.CursorPos
            }
        }

        $this.Buffers = @(
            [PsterminalUiBuffer]::Empty($this.ViewportArea),
            [PsterminalUiBuffer]::Empty($this.ViewportArea)
        )
    }

    hidden [hashtable] ComputeInlineArea([PsterminalUiSize]$size, [int]$offsetInPrev) {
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
            Area      = [PsterminalUiRect]::new(0, $row, $size.Width, $maxHeight)
            CursorPos = $pos
        }
    }

    [PsterminalUiBuffer] CurrentBuffer() {
        return $this.Buffers[$this.CurrentIndex]
    }

    [PsterminalUiBuffer] PreviousBuffer() {
        return $this.Buffers[1 - $this.CurrentIndex]
    }

    [PsterminalUiFrame] GetFrame() {
        return [PsterminalUiFrame]::new(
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
            $this.LastKnownCursorPos = [PsterminalUiPosition]::new($last.X, $last.Y)
        }
        $this.Backend.Draw($updates)
    }

    [void] SwapBuffers() {
        $this.Buffers[1 - $this.CurrentIndex].Reset()
        $this.CurrentIndex = 1 - $this.CurrentIndex
    }

    [void] Clear() {
        if ($this.ViewportMode -eq [PsterminalUiViewportMode]::Fullscreen) {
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
            ([PsterminalUiViewportMode]::Fullscreen) {
                $this.Backend.ClearRegion([PsterminalUiClearType]::All)
            }
            ([PsterminalUiViewportMode]::Inline) {
                $this.Backend.SetCursorPosition($this.ViewportArea.X, $this.ViewportArea.Y)
                $this.Backend.ClearRegion([PsterminalUiClearType]::AfterCursor)
            }
            ([PsterminalUiViewportMode]::Fixed) {
                if (-not $this.ViewportArea.IsEmpty()) {
                    $emptyCell = [PsterminalUiCell]::new()
                    $updates = [System.Collections.Generic.List[PsterminalUiDiffUpdate]]::new([int]$this.ViewportArea.Area())
                    for ($y = $this.ViewportArea.Top(); $y -lt $this.ViewportArea.Bottom(); $y++) {
                        for ($x = $this.ViewportArea.Left(); $x -lt $this.ViewportArea.Right(); $x++) {
                            $updates.Add([PsterminalUiDiffUpdate]::new($x, $y, $emptyCell))
                        }
                    }
                    $this.Backend.Draw($updates)
                }
            }
        }
        $this.PreviousBuffer().Reset()
    }

    [void] Resize([PsterminalUiRect]$area) {
        if ($null -eq $area) { return }
        $nextArea = $area
        $restoreCursor = $null

        if ($this.ViewportMode -eq [PsterminalUiViewportMode]::Inline) {
            $offsetInPrev = [Math]::Max(0, $this.LastKnownCursorPos.Y - $this.ViewportArea.Top())
            $res = $this.ComputeInlineArea($area.AsSize(), $offsetInPrev)
            $nextArea = $res.Area
            $restoreCursor = $res.CursorPos
        }

        if ($nextArea.Width -lt $this.ViewportArea.Width) {
            if ($this.ViewportMode -eq [PsterminalUiViewportMode]::Fullscreen) {
                $nextArea = [PsterminalUiRect]::new($nextArea.X, 0, $nextArea.Width, $nextArea.Height)
            }
            elseif ($this.ViewportMode -eq [PsterminalUiViewportMode]::Fixed) {
                $nextArea = [PsterminalUiRect]::new($nextArea.X, 0, $nextArea.Width, $nextArea.Height)
                $this.Backend.ClearRegion([PsterminalUiClearType]::All)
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
        if ($this.ViewportMode -eq [PsterminalUiViewportMode]::Fullscreen -or $this.ViewportMode -eq [PsterminalUiViewportMode]::Inline) {
            $currentArea = [PsterminalUiRect]::FromSize($this.Backend.GetSize())
            if (-not $currentArea.Equals($this.LastKnownArea)) {
                $this.Resize($currentArea)
            }
        }
    }

    [PsterminalUiCompletedFrame] Draw([scriptblock]$renderCallback) {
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

        return [PsterminalUiCompletedFrame]::new($completedBuf, $this.ViewportArea, $this.FrameCount)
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
