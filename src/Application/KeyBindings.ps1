# Declarative keyboard binding registry

class PsterminalUiKeyBinding {
    [PsterminalUiKey]$Key
    [string]$Character
    [PsterminalUiKeyModifiers]$Modifiers
    [string]$Description
    [scriptblock]$Action

    PsterminalUiKeyBinding([PsterminalUiKey]$key, [string]$char, [PsterminalUiKeyModifiers]$modifiers, [string]$description, [scriptblock]$action) {
        $this.Key = $key
        $this.Character = if ($null -eq $char) { '' } else { $char }
        $this.Modifiers = $modifiers
        $this.Description = if ($null -eq $description) { '' } else { $description }
        $this.Action = $action
    }

    [bool] Matches([PsterminalUiKeyEvent]$ev) {
        if ($null -eq $ev) { return $false }
        if ($this.Key -ne $ev.Key -or $this.Modifiers -ne $ev.Modifiers) { return $false }
        if ($this.Key -eq [PsterminalUiKey]::Character) {
            return $this.Character -ceq $ev.Character
        }
        return $true
    }
}

class PsterminalUiKeyMap {
    [System.Collections.Generic.List[PsterminalUiKeyBinding]]$Bindings

    PsterminalUiKeyMap() {
        $this.Bindings = [System.Collections.Generic.List[PsterminalUiKeyBinding]]::new()
    }

    [void] Bind([string]$shortcut, [string]$description, [scriptblock]$action) {
        $parsed = [PsterminalUiKeyMap]::ParseShortcut($shortcut)
        $this.Bindings.Add([PsterminalUiKeyBinding]::new($parsed.Key, $parsed.Char, $parsed.Modifiers, $description, $action))
    }

    [bool] Dispatch([PsterminalUiKeyEvent]$keyEvent, [object]$state, [object]$app) {
        foreach ($b in $this.Bindings) {
            if ($b.Matches($keyEvent)) {
                if ($null -ne $b.Action) {
                    & $b.Action $keyEvent $state $app
                }
                return $true
            }
        }
        return $false
    }

    static [hashtable] ParseShortcut([string]$shortcut) {
        if ([string]::IsNullOrWhiteSpace($shortcut)) {
            throw [System.ArgumentException]::new('Shortcut cannot be empty.')
        }
        $parts = $shortcut.Split('+')
        $mods = [int][PsterminalUiKeyModifiers]::None
        $keyPart = $parts[$parts.Length - 1].Trim()
        for ($i = 0; $i -lt $parts.Length - 1; $i++) {
            switch ($parts[$i].Trim().ToLowerInvariant()) {
                'ctrl' { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Control }
                'control' { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Control }
                'alt' { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Alt }
                'shift' { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Shift }
            }
        }

        $key = [PsterminalUiKey]::None
        $ch = ''
        if ($keyPart.Length -eq 1 -and $keyPart -ne ' ') {
            $key = [PsterminalUiKey]::Character
            $ch = $keyPart
            if (($mods -band [int][PsterminalUiKeyModifiers]::Control) -ne 0) {
                $ch = $ch.ToLowerInvariant()
            }
        }
        else {
            switch ($keyPart.ToLowerInvariant()) {
                'enter' { $key = [PsterminalUiKey]::Enter }
                'esc' { $key = [PsterminalUiKey]::Escape }
                'escape' { $key = [PsterminalUiKey]::Escape }
                'backspace' { $key = [PsterminalUiKey]::Backspace }
                'tab' { $key = [PsterminalUiKey]::Tab }
                'backtab' { $key = [PsterminalUiKey]::BackTab; $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Shift }
                'space' { $key = [PsterminalUiKey]::Space; $ch = ' ' }
                'delete' { $key = [PsterminalUiKey]::Delete }
                'del' { $key = [PsterminalUiKey]::Delete }
                'insert' { $key = [PsterminalUiKey]::Insert }
                'ins' { $key = [PsterminalUiKey]::Insert }
                'home' { $key = [PsterminalUiKey]::Home }
                'end' { $key = [PsterminalUiKey]::End }
                'pageup' { $key = [PsterminalUiKey]::PageUp }
                'pgup' { $key = [PsterminalUiKey]::PageUp }
                'pagedown' { $key = [PsterminalUiKey]::PageDown }
                'pgdn' { $key = [PsterminalUiKey]::PageDown }
                'up' { $key = [PsterminalUiKey]::Up }
                'down' { $key = [PsterminalUiKey]::Down }
                'left' { $key = [PsterminalUiKey]::Left }
                'right' { $key = [PsterminalUiKey]::Right }
                default {
                    $parsedEnum = [PsterminalUiKey]::None
                    if ([System.Enum]::TryParse([PsterminalUiKey], $keyPart, $true, [ref]$parsedEnum)) {
                        $key = $parsedEnum
                    }
                    else {
                        throw [System.FormatException]::new("Unrecognized shortcut key '$keyPart'.")
                    }
                }
            }
        }
        return @{
            Key       = $key
            Char      = $ch
            Modifiers = [PsterminalUiKeyModifiers]$mods
        }
    }
}
