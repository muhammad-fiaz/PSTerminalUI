# Immediate-mode Frame and CompletedFrame types

class PsterminalUiFrame {
    [PsterminalUiRect]$Area
    [PsterminalUiBuffer]$Buffer
    [PsterminalUiPosition]$CursorPosition
    [bool]$HasCursorPosition
    [long]$FrameCount
    [PsterminalUiTheme]$Theme
    [PsterminalUiTerminalCapabilities]$Capabilities

    PsterminalUiFrame(
        [PsterminalUiRect]$area,
        [PsterminalUiBuffer]$buffer,
        [long]$frameCount,
        [PsterminalUiTheme]$theme,
        [PsterminalUiTerminalCapabilities]$capabilities
    ) {
        $this.Area = $area
        $this.Buffer = $buffer
        $this.CursorPosition = [PsterminalUiPosition]::new(0, 0)
        $this.HasCursorPosition = $false
        $this.FrameCount = $frameCount
        $this.Theme = if ($null -ne $theme) { $theme } else { $script:PSTerminalUICurrentTheme }
        $this.Capabilities = $capabilities
    }

    [void] SetCursorPosition([int]$x, [int]$y) {
        $this.CursorPosition = [PsterminalUiPosition]::new($x, $y)
        $this.HasCursorPosition = $true
    }

    [void] SetCursorPosition([PsterminalUiPosition]$pos) {
        if ($null -ne $pos) {
            $this.CursorPosition = $pos
            $this.HasCursorPosition = $true
        }
    }

    [void] RenderWidget([object]$widget, [PsterminalUiRect]$area) {
        if ($null -eq $widget -or $null -eq $area) { return }
        if ($widget -is [string]) {
            $this.Buffer.SetString($area.X, $area.Y, $widget, [PsterminalUiStyle]::Default())
            return
        }
        if ($widget -is [PsterminalUiLine]) {
            $this.Buffer.RenderTextLine($widget, $area, [PsterminalUiStyle]::Default())
            return
        }
        if ($widget -is [PsterminalUiText]) {
            $clipped = $this.Buffer.Area.Intersection($area)
            if ($clipped.IsEmpty()) { return }
            $this.Buffer.SetStyle($clipped, $widget.Style)
            $maxLines = [Math]::Min($widget.Lines.Count, $clipped.Height)
            for ($i = 0; $i -lt $maxLines; $i++) {
                $lineRect = [PsterminalUiRect]::new($clipped.X, $clipped.Y + $i, $clipped.Width, 1)
                $base = $widget.Style
                $line = $widget.Lines[$i]
                if ($widget.HasAlignment -and (-not $line.HasAlignment)) {
                    $lineCopy = [PsterminalUiLine]::new($line.Spans.ToArray())
                    $lineCopy.Style = $line.Style
                    $lineCopy.HasAlignment = $true
                    $lineCopy.Alignment = $widget.Alignment
                    $this.Buffer.RenderTextLine($lineCopy, $lineRect, $base)
                }
                else {
                    $this.Buffer.RenderTextLine($line, $lineRect, $base)
                }
            }
            return
        }
        if ($widget.PSObject.Methods.Name -contains 'Render') {
            $widget.Render($area, $this.Buffer)
            return
        }
        throw [System.ArgumentException]::new("Object of type '$($widget.GetType().Name)' does not implement Render(area, buffer).")
    }

    [void] RenderStatefulWidget([object]$widget, [PsterminalUiRect]$area, [object]$state) {
        if ($null -eq $widget -or $null -eq $area) { return }
        if ($widget.PSObject.Methods.Name -contains 'RenderStateful') {
            $widget.RenderStateful($area, $this.Buffer, $state)
            return
        }
        if ($widget.PSObject.Methods.Name -contains 'Render') {
            $widget.Render($area, $this.Buffer)
            return
        }
        throw [System.ArgumentException]::new("Object of type '$($widget.GetType().Name)' does not implement RenderStateful(area, buffer, state).")
    }
}

class PsterminalUiCompletedFrame {
    [PsterminalUiBuffer]$Buffer
    [PsterminalUiRect]$Area
    [long]$Count

    PsterminalUiCompletedFrame([PsterminalUiBuffer]$buffer, [PsterminalUiRect]$area, [long]$count) {
        $this.Buffer = $buffer
        $this.Area = $area
        $this.Count = $count
    }
}
