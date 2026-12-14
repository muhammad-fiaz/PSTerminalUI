# Overlay widgets: Popup, Modal, and interactive Dialog

class PstuiPopup : PstuiWidget {
    [object]$Child
    [PstuiBlock]$Block
    [int]$WidthPercent
    [int]$HeightPercent
    [int]$FixedWidth
    [int]$FixedHeight
    [bool]$IsOpen

    PstuiPopup() : base() {
        $this.Child = $null
        $this.Block = [PstuiBlock]::Bordered()
        $this.Block.BorderType = [PstuiBorderType]::Rounded
        $this.Block.Shadow = $true
        $this.WidthPercent = 60
        $this.HeightPercent = 40
        $this.FixedWidth = 0
        $this.FixedHeight = 0
        $this.IsOpen = $true
    }

    [PstuiRect] ComputePopupArea([PstuiRect]$parentArea) {
        $w = if ($this.FixedWidth -gt 0) {
            [Math]::Min($parentArea.Width, $this.FixedWidth)
        }
        else {
            [Math]::Max(4, [int][Math]::Round($parentArea.Width * ($this.WidthPercent / 100.0)))
        }
        $h = if ($this.FixedHeight -gt 0) {
            [Math]::Min($parentArea.Height, $this.FixedHeight)
        }
        else {
            [Math]::Max(3, [int][Math]::Round($parentArea.Height * ($this.HeightPercent / 100.0)))
        }
        return $parentArea.Centered($w, $h)
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderInternal($area, $buffer, $null)
    }

    [void] RenderInFrame([PstuiRect]$area, [PstuiFrame]$frame) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderInternal($area, $frame.Buffer, $frame)
    }

    hidden [void] RenderInternal([PstuiRect]$area, [PstuiBuffer]$buffer, [PstuiFrame]$frame) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }

        $popupArea = $this.ComputePopupArea($clipped).Intersection($clipped)
        $this.LastRenderedArea = $popupArea
        if ($popupArea.IsEmpty()) { return }

        $clr = [PstuiClear]::new()
        $clr.Style = $this.Style
        $clr.Render($popupArea, $buffer)

        $inner = $popupArea
        if ($null -ne $this.Block) {
            $this.Block.Render($popupArea, $buffer)
            $inner = $this.Block.Inner($popupArea)
        }
        if (-not $inner.IsEmpty() -and $null -ne $this.Child) {
            [PstuiWidgetHelper]::RenderChild($this.Child, $inner, $buffer, $frame)
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if (-not $this.Visible -or (-not $this.IsOpen)) { return $false }
        return [PstuiWidgetHelper]::DispatchChildEvent($this.Child, $event, $context)
    }
}

class PstuiModal : PstuiPopup {
    [bool]$DimBackdrop
    [bool]$CloseOnEscape

    PstuiModal() : base() {
        $this.DimBackdrop = $true
        $this.CloseOnEscape = $true
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderModal($area, $buffer, $null)
    }

    [void] RenderInFrame([PstuiRect]$area, [PstuiFrame]$frame) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderModal($area, $frame.Buffer, $frame)
    }

    hidden [void] RenderModal([PstuiRect]$area, [PstuiBuffer]$buffer, [PstuiFrame]$frame) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }

        if ($this.DimBackdrop) {
            $dimStyle = [PstuiStyle]::Default().WithModifier([PstuiModifier]::Dim)
            $buffer.SetStyle($clipped, $dimStyle)
        }
        $this.RenderInternal($clipped, $buffer, $frame)
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if (-not $this.Visible -or (-not $this.IsOpen)) { return $false }
        if ($event -is [PstuiKeyEvent] -and $event.Key -eq [PstuiKey]::Escape -and $this.CloseOnEscape) {
            $this.IsOpen = $false
            return $true
        }
        $null = [PstuiWidgetHelper]::DispatchChildEvent($this.Child, $event, $context)
        # Modals trap keyboard/mouse events while open.
        return $true
    }
}

class PstuiDialog : PstuiModal {
    [string]$Title
    [string]$Message
    [System.Collections.Generic.List[PstuiButton]]$Buttons
    [int]$FocusedButtonIndex
    [string]$Result
    [scriptblock]$OnResult

    PstuiDialog([string]$title, [string]$message) : base() {
        $this.Title = if ($null -eq $title) { '' } else { $title }
        $this.Message = if ($null -eq $message) { '' } else { $message }
        $this.Buttons = [System.Collections.Generic.List[PstuiButton]]::new()
        $this.FocusedButtonIndex = 0
        $this.Result = ''
        $this.OnResult = $null
        $this.WidthPercent = 55
        $this.HeightPercent = 35
        if (-not [string]::IsNullOrEmpty($this.Title)) {
            $this.Block.AddTitle($this.Title, $null, $null)
        }
    }

    [void] AddButton([string]$label) {
        $btn = [PstuiButton]::new($label)
        $dlg = $this
        $lbl = $label
        $btn.OnClick = {
            param($b, $ctx)
            $dlg.Result = $lbl
            $dlg.IsOpen = $false
            if ($null -ne $dlg.OnResult) { & $dlg.OnResult $lbl $dlg $ctx }
        }.GetNewClosure()
        $this.Buttons.Add($btn)
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.RenderDialog($area, $buffer, $null)
    }

    [void] RenderInFrame([PstuiRect]$area, [PstuiFrame]$frame) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $area -or $null -eq $frame) { return }
        $this.RenderDialog($area, $frame.Buffer, $frame)
    }

    hidden [void] RenderDialog([PstuiRect]$area, [PstuiBuffer]$buffer, [PstuiFrame]$frame) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }

        if ($this.DimBackdrop) {
            $buffer.SetStyle($clipped, [PstuiStyle]::Default().WithModifier([PstuiModifier]::Dim))
        }

        $popupArea = $this.ComputePopupArea($clipped).Intersection($clipped)
        $this.LastRenderedArea = $popupArea
        if ($popupArea.IsEmpty()) { return }

        $clr = [PstuiClear]::new()
        $clr.Style = $this.Style
        $clr.Render($popupArea, $buffer)
        $this.Block.Render($popupArea, $buffer)
        $inner = $this.Block.Inner($popupArea)
        if ($inner.IsEmpty()) { return }

        $btnRowH = if ($this.Buttons.Count -gt 0 -and $inner.Height -ge 2) { 1 } else { 0 }
        $msgArea = [PstuiRect]::new($inner.X, $inner.Y, $inner.Width, [Math]::Max(0, $inner.Height - $btnRowH))
        if (-not $msgArea.IsEmpty() -and (-not [string]::IsNullOrEmpty($this.Message))) {
            $para = [PstuiParagraph]::new($this.Message)
            $para.Wrap = $true
            $para.Style = $this.Style
            $para.Render($msgArea, $buffer)
        }

        if ($btnRowH -gt 0) {
            $btnY = $inner.Bottom() - 1
            $btnConstraints = [PstuiConstraint[]]::new($this.Buttons.Count)
            for ($i = 0; $i -lt $this.Buttons.Count; $i++) {
                $btnConstraints[$i] = [PstuiConstraint]::Length([Math]::Max(6, $this.Buttons[$i].Label.Length + 4))
                $this.Buttons[$i].Focused = ($i -eq $this.FocusedButtonIndex)
            }
            $btnLayout = [PstuiLayout]::Horizontal($btnConstraints).WithFlex([PstuiFlex]::Center).WithSpacing(2)
            $btnRects = $btnLayout.Split([PstuiRect]::new($inner.X, $btnY, $inner.Width, 1))
            for ($i = 0; $i -lt $this.Buttons.Count -and $i -lt $btnRects.Length; $i++) {
                $this.Buttons[$i].Render($btnRects[$i], $buffer)
            }
        }
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if (-not $this.Visible -or (-not $this.IsOpen) -or $null -eq $event) { return $false }

        if ($event -is [PstuiKeyEvent]) {
            if ($event.Key -eq [PstuiKey]::Escape -and $this.CloseOnEscape) {
                $this.Result = 'Cancel'
                $this.IsOpen = $false
                if ($null -ne $this.OnResult) { & $this.OnResult 'Cancel' $this $context }
                return $true
            }
            if ($this.Buttons.Count -gt 0) {
                if ($event.Key -eq [PstuiKey]::Left -or $event.Key -eq [PstuiKey]::BackTab) {
                    $this.FocusedButtonIndex = ($this.FocusedButtonIndex - 1 + $this.Buttons.Count) % $this.Buttons.Count
                    return $true
                }
                if ($event.Key -eq [PstuiKey]::Right -or $event.Key -eq [PstuiKey]::Tab) {
                    $this.FocusedButtonIndex = ($this.FocusedButtonIndex + 1) % $this.Buttons.Count
                    return $true
                }
                if ($event.Key -eq [PstuiKey]::Enter -or $event.Key -eq [PstuiKey]::Space) {
                    $this.Buttons[$this.FocusedButtonIndex].Focused = $true
                    return $this.Buttons[$this.FocusedButtonIndex].HandleEvent($event, $context)
                }
            }
        }
        elseif ($event -is [PstuiMouseEvent]) {
            foreach ($b in $this.Buttons) {
                if ($b.HandleEvent($event, $context)) { return $true }
            }
        }
        return $true
    }
}
