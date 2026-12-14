# Input and lifecycle event types

class PsterminalUiEvent {
    [PsterminalUiEventKind]$Kind
    [System.DateTimeOffset]$Timestamp
    [bool]$Handled

    PsterminalUiEvent([PsterminalUiEventKind]$kind) {
        $this.Kind = $kind
        $this.Timestamp = [System.DateTimeOffset]::UtcNow
        $this.Handled = $false
    }
}

class PsterminalUiKeyEvent : PsterminalUiEvent {
    [PsterminalUiKey]$Key
    [string]$Character
    [PsterminalUiKeyModifiers]$Modifiers

    PsterminalUiKeyEvent([PsterminalUiKey]$key, [string]$character, [PsterminalUiKeyModifiers]$modifiers) : base([PsterminalUiEventKind]::Key) {
        $this.Key = $key
        $this.Character = if ($null -eq $character) { '' } else { $character }
        $this.Modifiers = $modifiers
    }

    [bool] HasCtrl() {
        return (([int]$this.Modifiers -band [int][PsterminalUiKeyModifiers]::Control) -ne 0)
    }

    [bool] HasAlt() {
        return (([int]$this.Modifiers -band [int][PsterminalUiKeyModifiers]::Alt) -ne 0)
    }

    [bool] HasShift() {
        return (([int]$this.Modifiers -band [int][PsterminalUiKeyModifiers]::Shift) -ne 0)
    }

    [bool] IsChar([string]$ch) {
        return $this.Key -eq [PsterminalUiKey]::Character -and $this.Character -eq $ch
    }

    [bool] Matches([PsterminalUiKey]$key, [PsterminalUiKeyModifiers]$modifiers) {
        return $this.Key -eq $key -and $this.Modifiers -eq $modifiers
    }

    [string] ToShortcutString() {
        $parts = [System.Collections.Generic.List[string]]::new()
        if ($this.HasCtrl()) { $parts.Add('Ctrl') }
        if ($this.HasAlt()) { $parts.Add('Alt') }
        if ($this.HasShift() -and $this.Key -ne [PsterminalUiKey]::Character) { $parts.Add('Shift') }

        $keyName = if ($this.Key -eq [PsterminalUiKey]::Character -and (-not [string]::IsNullOrEmpty($this.Character))) {
            $this.Character
        }
        else {
            $this.Key.ToString()
        }
        $parts.Add($keyName)
        return ($parts -join '+')
    }
}

class PsterminalUiMouseEvent : PsterminalUiEvent {
    [PsterminalUiMouseAction]$Action
    [PsterminalUiMouseButton]$Button
    [int]$X
    [int]$Y
    [PsterminalUiKeyModifiers]$Modifiers

    PsterminalUiMouseEvent([PsterminalUiMouseAction]$action, [PsterminalUiMouseButton]$button, [int]$x, [int]$y, [PsterminalUiKeyModifiers]$modifiers) : base([PsterminalUiEventKind]::Mouse) {
        $this.Action = $action
        $this.Button = $button
        $this.X = [Math]::Max(0, $x)
        $this.Y = [Math]::Max(0, $y)
        $this.Modifiers = $modifiers
    }
}

class PsterminalUiResizeEvent : PsterminalUiEvent {
    [int]$Width
    [int]$Height

    PsterminalUiResizeEvent([int]$width, [int]$height) : base([PsterminalUiEventKind]::Resize) {
        $this.Width = [Math]::Max(0, $width)
        $this.Height = [Math]::Max(0, $height)
    }
}

class PsterminalUiTickEvent : PsterminalUiEvent {
    [long]$FrameCount
    [double]$DeltaSeconds

    PsterminalUiTickEvent([long]$frameCount, [double]$deltaSeconds) : base([PsterminalUiEventKind]::Tick) {
        $this.FrameCount = $frameCount
        $this.DeltaSeconds = $deltaSeconds
    }
}

class PsterminalUiPasteEvent : PsterminalUiEvent {
    [string]$Text

    PsterminalUiPasteEvent([string]$text) : base([PsterminalUiEventKind]::Paste) {
        $this.Text = if ($null -eq $text) { '' } else { $text }
    }
}
