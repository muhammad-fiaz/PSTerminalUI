# Console input reader bridging System.Console.ReadKey, VT sequence bursts, and window resize polling

class PstuiInputReader {
    hidden [PstuiSize]$LastSize
    hidden [PstuiVtInputParser]$VtParser
    hidden [System.Collections.Generic.Queue[PstuiEvent]]$Pending

    PstuiInputReader() {
        $this.LastSize = Get-PSTUISafeConsoleSize
        $this.VtParser = [PstuiVtInputParser]::new()
        $this.Pending = [System.Collections.Generic.Queue[PstuiEvent]]::new()
    }

    static [PstuiKeyEvent] ConvertConsoleKeyInfo([System.ConsoleKeyInfo]$keyInfo) {
        $mods = [int][PstuiKeyModifiers]::None
        if (($keyInfo.Modifiers -band [System.ConsoleModifiers]::Shift) -ne 0) {
            $mods = $mods -bor [int][PstuiKeyModifiers]::Shift
        }
        if (($keyInfo.Modifiers -band [System.ConsoleModifiers]::Alt) -ne 0) {
            $mods = $mods -bor [int][PstuiKeyModifiers]::Alt
        }
        if (($keyInfo.Modifiers -band [System.ConsoleModifiers]::Control) -ne 0) {
            $mods = $mods -bor [int][PstuiKeyModifiers]::Control
        }
        $pMods = [PstuiKeyModifiers]$mods

        $mapped = switch ($keyInfo.Key) {
            ([System.ConsoleKey]::Enter) { [PstuiKey]::Enter }
            ([System.ConsoleKey]::Escape) { [PstuiKey]::Escape }
            ([System.ConsoleKey]::Backspace) { [PstuiKey]::Backspace }
            ([System.ConsoleKey]::Tab) {
                if (($mods -band [int][PstuiKeyModifiers]::Shift) -ne 0) { [PstuiKey]::BackTab } else { [PstuiKey]::Tab }
            }
            ([System.ConsoleKey]::Spacebar) { [PstuiKey]::Space }
            ([System.ConsoleKey]::Delete) { [PstuiKey]::Delete }
            ([System.ConsoleKey]::Insert) { [PstuiKey]::Insert }
            ([System.ConsoleKey]::Home) { [PstuiKey]::Home }
            ([System.ConsoleKey]::End) { [PstuiKey]::End }
            ([System.ConsoleKey]::PageUp) { [PstuiKey]::PageUp }
            ([System.ConsoleKey]::PageDown) { [PstuiKey]::PageDown }
            ([System.ConsoleKey]::UpArrow) { [PstuiKey]::Up }
            ([System.ConsoleKey]::DownArrow) { [PstuiKey]::Down }
            ([System.ConsoleKey]::LeftArrow) { [PstuiKey]::Left }
            ([System.ConsoleKey]::RightArrow) { [PstuiKey]::Right }
            ([System.ConsoleKey]::F1) { [PstuiKey]::F1 }
            ([System.ConsoleKey]::F2) { [PstuiKey]::F2 }
            ([System.ConsoleKey]::F3) { [PstuiKey]::F3 }
            ([System.ConsoleKey]::F4) { [PstuiKey]::F4 }
            ([System.ConsoleKey]::F5) { [PstuiKey]::F5 }
            ([System.ConsoleKey]::F6) { [PstuiKey]::F6 }
            ([System.ConsoleKey]::F7) { [PstuiKey]::F7 }
            ([System.ConsoleKey]::F8) { [PstuiKey]::F8 }
            ([System.ConsoleKey]::F9) { [PstuiKey]::F9 }
            ([System.ConsoleKey]::F10) { [PstuiKey]::F10 }
            ([System.ConsoleKey]::F11) { [PstuiKey]::F11 }
            ([System.ConsoleKey]::F12) { [PstuiKey]::F12 }
            default { [PstuiKey]::Character }
        }

        if ($mapped -eq [PstuiKey]::Space) {
            return [PstuiKeyEvent]::new([PstuiKey]::Space, ' ', $pMods)
        }
        if ($mapped -ne [PstuiKey]::Character) {
            return [PstuiKeyEvent]::new($mapped, '', $pMods)
        }

        $ch = $keyInfo.KeyChar
        if ($ch -eq [char]0) {
            # Fallback to letter when Control modifier produces NUL or non-printable keychar
            $keyStr = $keyInfo.Key.ToString()
            if ($keyStr.Length -eq 1) {
                $chStr = if (($mods -band [int][PstuiKeyModifiers]::Shift) -ne 0) { $keyStr } else { $keyStr.ToLowerInvariant() }
                return [PstuiKeyEvent]::new([PstuiKey]::Character, $chStr, $pMods)
            }
            return [PstuiKeyEvent]::new([PstuiKey]::None, '', $pMods)
        }
        if ([int]$ch -ge 1 -and [int]$ch -le 26 -and ($mods -band [int][PstuiKeyModifiers]::Control) -ne 0) {
            $letter = [string][char]([int][char]'a' + [int]$ch - 1)
            return [PstuiKeyEvent]::new([PstuiKey]::Character, $letter, $pMods)
        }
        return [PstuiKeyEvent]::new([PstuiKey]::Character, [string]$ch, $pMods)
    }

    [PstuiEvent] ReadConsoleEvent([int]$timeoutMs) {
        if ($this.Pending.Count -gt 0) {
            return $this.Pending.Dequeue()
        }

        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        while ($true) {
            # Check terminal resize first
            $curSize = Get-PSTUISafeConsoleSize
            if (-not $curSize.Equals($this.LastSize)) {
                $this.LastSize = $curSize
                return [PstuiResizeEvent]::new($curSize.Width, $curSize.Height)
            }

            try {
                if ([System.Console]::KeyAvailable) {
                    $keyInfo = [System.Console]::ReadKey($true)
                    # If ESC arrived and buffered bytes follow immediately, read the VT burst (mouse, paste, etc.)
                    if ($keyInfo.Key -eq [System.ConsoleKey]::Escape -and [System.Console]::KeyAvailable) {
                        $sb = [System.Text.StringBuilder]::new()
                        $null = $sb.Append([char]0x1B)
                        $guard = 0
                        while ([System.Console]::KeyAvailable -and $guard -lt 256) {
                            $nextKey = [System.Console]::ReadKey($true)
                            if ($nextKey.KeyChar -ne [char]0) {
                                $null = $sb.Append($nextKey.KeyChar)
                            }
                            $guard++
                        }
                        $parsed = $this.VtParser.Parse($sb.ToString())
                        foreach ($ev in $parsed) {
                            $this.Pending.Enqueue($ev)
                        }
                        if ($this.Pending.Count -gt 0) {
                            return $this.Pending.Dequeue()
                        }
                    }
                    return [PstuiInputReader]::ConvertConsoleKeyInfo($keyInfo)
                }
            }
            catch {
                Write-PSTUIDiagnosticInternal -Category 'InputReader' -Message 'Console input poll error.' -Level ([PstuiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
                return $null
            }

            if ($timeoutMs -le 0 -or $sw.ElapsedMilliseconds -ge $timeoutMs) {
                return $null
            }
            $rem = [int][Math]::Min(12, [Math]::Max(1, $timeoutMs - $sw.ElapsedMilliseconds))
            [System.Threading.Thread]::Sleep($rem)
        }
        return $null
    }
}
