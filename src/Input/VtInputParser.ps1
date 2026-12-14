# ANSI / Virtual Terminal input sequence parser (keys, modifiers, SGR mouse, bracketed paste, focus)

class PsterminalUiVtInputParser {
    PsterminalUiVtInputParser() {}

    hidden static [PsterminalUiKeyModifiers] DecodeXtermModifier([int]$param) {
        $code = [Math]::Max(0, $param - 1)
        $mods = [int][PsterminalUiKeyModifiers]::None
        if (($code -band 1) -ne 0) { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Shift }
        if (($code -band 2) -ne 0) { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Alt }
        if (($code -band 4) -ne 0) { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Control }
        return [PsterminalUiKeyModifiers]$mods
    }

    hidden static [PsterminalUiMouseEvent] ParseSgrMouse([string]$body, [char]$finalChar) {
        # Format: <btn;x;y (1-based coords in terminal; M = press/drag/move/wheel, m = release)
        $raw = $body.Substring(1)
        $parts = $raw.Split(';')
        if ($parts.Length -lt 3) { return $null }

        $cb = 0
        $x1 = 1
        $y1 = 1
        if (-not ([int]::TryParse($parts[0], [ref]$cb) -and [int]::TryParse($parts[1], [ref]$x1) -and [int]::TryParse($parts[2], [ref]$y1))) {
            return $null
        }

        $mods = [int][PsterminalUiKeyModifiers]::None
        if (($cb -band 4) -ne 0) { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Shift }
        if (($cb -band 8) -ne 0) { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Alt }
        if (($cb -band 16) -ne 0) { $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Control }

        $x = [Math]::Max(0, $x1 - 1)
        $y = [Math]::Max(0, $y1 - 1)

        $isWheel = ($cb -band 64) -ne 0
        $isMotion = ($cb -band 32) -ne 0
        $lowBtn = $cb -band 3

        if ($isWheel) {
            $wheelAction = switch ($lowBtn) {
                0 { [PsterminalUiMouseAction]::ScrollUp }
                1 { [PsterminalUiMouseAction]::ScrollDown }
                2 { [PsterminalUiMouseAction]::ScrollLeft }
                3 { [PsterminalUiMouseAction]::ScrollRight }
                default { [PsterminalUiMouseAction]::ScrollUp }
            }
            return [PsterminalUiMouseEvent]::new($wheelAction, [PsterminalUiMouseButton]::None, $x, $y, [PsterminalUiKeyModifiers]$mods)
        }

        $btn = switch ($lowBtn) {
            0 { [PsterminalUiMouseButton]::Left }
            1 { [PsterminalUiMouseButton]::Middle }
            2 { [PsterminalUiMouseButton]::Right }
            default { [PsterminalUiMouseButton]::None }
        }

        $action = if ($finalChar -ceq 'm') {
            [PsterminalUiMouseAction]::Up
        }
        elseif ($isMotion) {
            if ($btn -eq [PsterminalUiMouseButton]::None) { [PsterminalUiMouseAction]::Move } else { [PsterminalUiMouseAction]::Drag }
        }
        else {
            [PsterminalUiMouseAction]::Down
        }

        return [PsterminalUiMouseEvent]::new($action, $btn, $x, $y, [PsterminalUiKeyModifiers]$mods)
    }

    hidden static [PsterminalUiEvent] ParseCsi([string]$body, [char]$finalChar) {
        if ($body.StartsWith('<') -and ($finalChar -ceq 'M' -or $finalChar -ceq 'm')) {
            return [PsterminalUiVtInputParser]::ParseSgrMouse($body, $finalChar)
        }

        [string[]]$parts = [string[]]::new(0)
        if (-not [string]::IsNullOrEmpty($body)) {
            $parts = $body.Split(';')
        }
        $mods = [PsterminalUiKeyModifiers]::None
        if ($parts.Length -ge 2) {
            $mVal = 1
            if ([int]::TryParse($parts[1], [ref]$mVal)) {
                $mods = [PsterminalUiVtInputParser]::DecodeXtermModifier($mVal)
            }
        }

        switch -CaseSensitive ($finalChar) {
            'A' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Up, '', $mods) }
            'B' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Down, '', $mods) }
            'C' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Right, '', $mods) }
            'D' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Left, '', $mods) }
            'H' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Home, '', $mods) }
            'F' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::End, '', $mods) }
            'Z' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::BackTab, '', [PsterminalUiKeyModifiers]::Shift) }
            'I' { return [PsterminalUiEvent]::new([PsterminalUiEventKind]::FocusGained) }
            'O' { return [PsterminalUiEvent]::new([PsterminalUiEventKind]::FocusLost) }
            'P' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::F1, '', $mods) }
            'Q' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::F2, '', $mods) }
            'R' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::F3, '', $mods) }
            'S' { return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::F4, '', $mods) }
            '~' {
                $code = 0
                if ($parts.Length -ge 1 -and [int]::TryParse($parts[0], [ref]$code)) {
                    $key = switch ($code) {
                        1 { [PsterminalUiKey]::Home }
                        2 { [PsterminalUiKey]::Insert }
                        3 { [PsterminalUiKey]::Delete }
                        4 { [PsterminalUiKey]::End }
                        5 { [PsterminalUiKey]::PageUp }
                        6 { [PsterminalUiKey]::PageDown }
                        7 { [PsterminalUiKey]::Home }
                        8 { [PsterminalUiKey]::End }
                        11 { [PsterminalUiKey]::F1 }
                        12 { [PsterminalUiKey]::F2 }
                        13 { [PsterminalUiKey]::F3 }
                        14 { [PsterminalUiKey]::F4 }
                        15 { [PsterminalUiKey]::F5 }
                        17 { [PsterminalUiKey]::F6 }
                        18 { [PsterminalUiKey]::F7 }
                        19 { [PsterminalUiKey]::F8 }
                        20 { [PsterminalUiKey]::F9 }
                        21 { [PsterminalUiKey]::F10 }
                        23 { [PsterminalUiKey]::F11 }
                        24 { [PsterminalUiKey]::F12 }
                        default { [PsterminalUiKey]::None }
                    }
                    if ($key -ne [PsterminalUiKey]::None) {
                        return [PsterminalUiKeyEvent]::new($key, '', $mods)
                    }
                }
            }
        }
        return $null
    }

    [System.Collections.Generic.List[PsterminalUiEvent]] Parse([string]$inputText) {
        $events = [System.Collections.Generic.List[PsterminalUiEvent]]::new()
        if ([string]::IsNullOrEmpty($inputText)) { return $events }

        $esc = [char]0x1B
        $i = 0
        $len = $inputText.Length

        while ($i -lt $len) {
            $ch = $inputText[$i]
            if ($ch -eq $esc) {
                if (($i + 1) -ge $len) {
                    $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Escape, '', [PsterminalUiKeyModifiers]::None))
                    $i++
                    continue
                }

                $next = $inputText[$i + 1]
                # CSI sequence: ESC [
                if ($next -eq '[') {
                    # Bracketed paste: ESC[200~ ... ESC[201~
                    if ($inputText.Substring($i).StartsWith("`e[200~")) {
                        $startPaste = $i + 6
                        $endSeq = "`e[201~"
                        $endIdx = $inputText.IndexOf($endSeq, $startPaste, [System.StringComparison]::Ordinal)
                        if ($endIdx -ge 0) {
                            $pasted = $inputText.Substring($startPaste, $endIdx - $startPaste)
                            $events.Add([PsterminalUiPasteEvent]::new($pasted))
                            $i = $endIdx + $endSeq.Length
                            continue
                        }
                    }

                    $j = $i + 2
                    while ($j -lt $len -and ([int]$inputText[$j] -lt 0x40 -or [int]$inputText[$j] -gt 0x7E)) {
                        $j++
                    }
                    if ($j -lt $len) {
                        $body = $inputText.Substring($i + 2, $j - ($i + 2))
                        $finalChar = $inputText[$j]
                        $ev = [PsterminalUiVtInputParser]::ParseCsi($body, $finalChar)
                        if ($null -ne $ev) {
                            $events.Add($ev)
                        }
                        $i = $j + 1
                        continue
                    }
                    # Incomplete CSI -> emit Escape
                    $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Escape, '', [PsterminalUiKeyModifiers]::None))
                    $i++
                    continue
                }

                # SS3 sequence: ESC O <final>
                if ($next -ceq 'O' -and ($i + 2) -lt $len) {
                    $ss3 = $inputText[$i + 2]
                    $key = switch -CaseSensitive ($ss3) {
                        'A' { [PsterminalUiKey]::Up }
                        'B' { [PsterminalUiKey]::Down }
                        'C' { [PsterminalUiKey]::Right }
                        'D' { [PsterminalUiKey]::Left }
                        'H' { [PsterminalUiKey]::Home }
                        'F' { [PsterminalUiKey]::End }
                        'P' { [PsterminalUiKey]::F1 }
                        'Q' { [PsterminalUiKey]::F2 }
                        'R' { [PsterminalUiKey]::F3 }
                        'S' { [PsterminalUiKey]::F4 }
                        default { [PsterminalUiKey]::None }
                    }
                    if ($key -ne [PsterminalUiKey]::None) {
                        $events.Add([PsterminalUiKeyEvent]::new($key, '', [PsterminalUiKeyModifiers]::None))
                        $i += 3
                        continue
                    }
                }

                # Alt + Character (ESC followed by printable char)
                if ([int]$next -ge 0x20 -and [int]$next -le 0x7E) {
                    $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, [string]$next, [PsterminalUiKeyModifiers]::Alt))
                    $i += 2
                    continue
                }

                $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Escape, '', [PsterminalUiKeyModifiers]::None))
                $i++
                continue
            }

            $code = [int]$ch
            switch ($code) {
                13 {
                    $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Enter, '', [PsterminalUiKeyModifiers]::None))
                    # Collapse CRLF into single Enter
                    if (($i + 1) -lt $len -and $inputText[$i + 1] -eq "`n") { $i++ }
                }
                10 { $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Enter, '', [PsterminalUiKeyModifiers]::None)) }
                9 { $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Tab, '', [PsterminalUiKeyModifiers]::None)) }
                8 { $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Backspace, '', [PsterminalUiKeyModifiers]::None)) }
                127 { $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Backspace, '', [PsterminalUiKeyModifiers]::None)) }
                32 { $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Space, ' ', [PsterminalUiKeyModifiers]::None)) }
                { $_ -ge 1 -and $_ -le 26 } {
                    $letter = [string][char]([int][char]'a' + $code - 1)
                    $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, $letter, [PsterminalUiKeyModifiers]::Control))
                }
                default {
                    # Handle UTF-16 surrogate pairs cleanly
                    if ([char]::IsHighSurrogate($ch) -and ($i + 1) -lt $len -and [char]::IsLowSurrogate($inputText[$i + 1])) {
                        $pair = $inputText.Substring($i, 2)
                        $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, $pair, [PsterminalUiKeyModifiers]::None))
                        $i++
                    }
                    else {
                        $events.Add([PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, [string]$ch, [PsterminalUiKeyModifiers]::None))
                    }
                }
            }
            $i++
        }

        return $events
    }
}

