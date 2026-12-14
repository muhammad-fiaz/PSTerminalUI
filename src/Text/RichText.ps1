# Rich text primitives: StyledGrapheme, Span, Line, Text, and ANSI sequence parsing

class PsterminalUiStyledGrapheme {
    [string]$Symbol
    [PsterminalUiStyle]$Style
    [int]$Width
    [bool]$IsWhitespace

    PsterminalUiStyledGrapheme([string]$symbol, [PsterminalUiStyle]$style, [int]$width) {
        $this.Symbol = $symbol
        $this.Style = $style
        $this.Width = $width
        $this.IsWhitespace = [string]::IsNullOrWhiteSpace($symbol) -and ($symbol -ne '')
    }
}

class PsterminalUiSpan {
    [string]$Content
    [PsterminalUiStyle]$Style

    PsterminalUiSpan() {
        $this.Content = ''
        $this.Style = [PsterminalUiStyle]::Default()
    }

    PsterminalUiSpan([string]$content) {
        $this.Content = if ($null -eq $content) { '' } else { $content }
        $this.Style = [PsterminalUiStyle]::Default()
    }

    PsterminalUiSpan([string]$content, [PsterminalUiStyle]$style) {
        $this.Content = if ($null -eq $content) { '' } else { $content }
        $this.Style = if ($null -eq $style) { [PsterminalUiStyle]::Default() } else { $style }
    }

    static [PsterminalUiSpan] Raw([string]$content) {
        return [PsterminalUiSpan]::new($content)
    }

    static [PsterminalUiSpan] Styled([string]$content, [PsterminalUiStyle]$style) {
        return [PsterminalUiSpan]::new($content, $style)
    }

    [int] Width() {
        return [PsterminalUiUnicode]::GetDisplayWidth($this.Content)
    }

    [System.Collections.Generic.List[PsterminalUiStyledGrapheme]] StyledGraphemes([PsterminalUiStyle]$baseStyle) {
        $resolved = if ($null -eq $baseStyle) { $this.Style } else { $baseStyle.Patch($this.Style) }
        $list = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
        if ([string]::IsNullOrEmpty($this.Content)) { return $list }

        if ([PsterminalUiUnicode]::IsAsciiPrintable($this.Content)) {
            $list.Capacity = $this.Content.Length
            for ($i = 0; $i -lt $this.Content.Length; $i++) {
                $ch = $this.Content.Substring($i, 1)
                $list.Add([PsterminalUiStyledGrapheme]::new($ch, $resolved, 1))
            }
            return $list
        }

        $enum = [System.Globalization.StringInfo]::GetTextElementEnumerator($this.Content)
        while ($enum.MoveNext()) {
            $g = $enum.GetTextElement()
            if ([PsterminalUiUnicode]::ContainsControl($g)) { continue }
            $w = [PsterminalUiUnicode]::GetGraphemeWidth($g)
            $list.Add([PsterminalUiStyledGrapheme]::new($g, $resolved, $w))
        }
        return $list
    }
}

class PsterminalUiLine {
    [System.Collections.Generic.List[PsterminalUiSpan]]$Spans
    [PsterminalUiStyle]$Style
    [bool]$HasAlignment
    [PsterminalUiAlignment]$Alignment

    PsterminalUiLine() {
        $this.Spans = [System.Collections.Generic.List[PsterminalUiSpan]]::new()
        $this.Style = [PsterminalUiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PsterminalUiAlignment]::Left
    }

    PsterminalUiLine([string]$text) {
        $this.Spans = [System.Collections.Generic.List[PsterminalUiSpan]]::new()
        $this.Style = [PsterminalUiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PsterminalUiAlignment]::Left
        if (-not [string]::IsNullOrEmpty($text)) {
            $clean = $text -replace "(`r`n|`n|`r)", ''
            if ($clean.Length -gt 0) {
                $this.Spans.Add([PsterminalUiSpan]::Raw($clean))
            }
        }
    }

    PsterminalUiLine([PsterminalUiSpan[]]$spans) {
        $this.Spans = [System.Collections.Generic.List[PsterminalUiSpan]]::new()
        $this.Style = [PsterminalUiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PsterminalUiAlignment]::Left
        if ($null -ne $spans) {
            foreach ($s in $spans) {
                if ($null -ne $s) { $this.Spans.Add($s) }
            }
        }
    }

    static [PsterminalUiLine] From([object]$value) {
        if ($null -eq $value) { return [PsterminalUiLine]::new() }
        if ($value -is [PsterminalUiLine]) { return $value }
        if ($value -is [PsterminalUiSpan]) { return [PsterminalUiLine]::new(@($value)) }
        if ($value -is [System.Collections.IEnumerable] -and $value -isnot [string]) {
            $line = [PsterminalUiLine]::new()
            foreach ($item in $value) {
                if ($item -is [PsterminalUiSpan]) { $line.Spans.Add($item) }
                elseif ($null -ne $item) { $line.Spans.Add([PsterminalUiSpan]::Raw([string]$item)) }
            }
            return $line
        }
        return [PsterminalUiLine]::new([string]$value)
    }

    [PsterminalUiLine] WithStyle([PsterminalUiStyle]$style) {
        if ($null -ne $style) { $this.Style = $style }
        return $this
    }

    [PsterminalUiLine] WithAlignment([PsterminalUiAlignment]$alignment) {
        $this.HasAlignment = $true
        $this.Alignment = $alignment
        return $this
    }

    [int] Width() {
        $total = 0
        foreach ($s in $this.Spans) {
            $total += $s.Width()
        }
        return $total
    }

    [System.Collections.Generic.List[PsterminalUiStyledGrapheme]] StyledGraphemes([PsterminalUiStyle]$baseStyle) {
        $lineStyle = if ($null -eq $baseStyle) { $this.Style } else { $baseStyle.Patch($this.Style) }
        $list = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
        foreach ($span in $this.Spans) {
            $list.AddRange($span.StyledGraphemes($lineStyle))
        }
        return $list
    }

    [string] ToPlainString() {
        if ($this.Spans.Count -eq 0) { return '' }
        $sb = [System.Text.StringBuilder]::new()
        foreach ($s in $this.Spans) {
            $null = $sb.Append($s.Content)
        }
        return $sb.ToString()
    }
}

class PsterminalUiText {
    [System.Collections.Generic.List[PsterminalUiLine]]$Lines
    [PsterminalUiStyle]$Style
    [bool]$HasAlignment
    [PsterminalUiAlignment]$Alignment

    PsterminalUiText() {
        $this.Lines = [System.Collections.Generic.List[PsterminalUiLine]]::new()
        $this.Style = [PsterminalUiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PsterminalUiAlignment]::Left
    }

    static [PsterminalUiText] Raw([string]$content) {
        $t = [PsterminalUiText]::new()
        if ($null -eq $content) { return $t }
        if ($content -eq '') {
            $t.Lines.Add([PsterminalUiLine]::new(''))
            return $t
        }
        $normalized = $content.Replace("`r`n", "`n").Replace("`r", "`n")
        $rawLines = $normalized.Split([char]"`n")
        foreach ($rl in $rawLines) {
            $t.Lines.Add([PsterminalUiLine]::new($rl))
        }
        return $t
    }

    static [PsterminalUiText] Styled([string]$content, [PsterminalUiStyle]$style) {
        $t = [PsterminalUiText]::Raw($content)
        if ($null -ne $style) { $t.Style = $style }
        return $t
    }

    static [PsterminalUiText] From([object]$value) {
        if ($null -eq $value) { return [PsterminalUiText]::new() }
        if ($value -is [PsterminalUiText]) { return $value }
        if ($value -is [PsterminalUiLine]) {
            $t = [PsterminalUiText]::new()
            $t.Lines.Add($value)
            return $t
        }
        if ($value -is [PsterminalUiSpan]) {
            $t = [PsterminalUiText]::new()
            $t.Lines.Add([PsterminalUiLine]::new(@($value)))
            return $t
        }
        if ($value -is [System.Collections.IEnumerable] -and $value -isnot [string]) {
            $t = [PsterminalUiText]::new()
            foreach ($item in $value) {
                $t.Lines.Add([PsterminalUiLine]::From($item))
            }
            return $t
        }
        return [PsterminalUiText]::Raw([string]$value)
    }

    static [PsterminalUiText] FromAnsi([string]$ansiString) {
        $t = [PsterminalUiText]::new()
        if ([string]::IsNullOrEmpty($ansiString)) { return $t }

        $normalized = $ansiString.Replace("`r`n", "`n").Replace("`r", "`n")
        $esc = [char]0x1B
        $currentStyle = [PsterminalUiStyle]::Default()

        foreach ($rawLine in $normalized.Split([char]"`n")) {
            $line = [PsterminalUiLine]::new()
            $i = 0
            $len = $rawLine.Length
            $textBuf = [System.Text.StringBuilder]::new()

            while ($i -lt $len) {
                if ($rawLine[$i] -eq $esc -and ($i + 1) -lt $len -and $rawLine[$i + 1] -eq '[') {
                    if ($textBuf.Length -gt 0) {
                        $line.Spans.Add([PsterminalUiSpan]::Styled($textBuf.ToString(), $currentStyle.Clone()))
                        $null = $textBuf.Clear()
                    }
                    $j = $i + 2
                    while ($j -lt $len -and ([int]$rawLine[$j] -lt 0x40 -or [int]$rawLine[$j] -gt 0x7E)) {
                        $j++
                    }
                    if ($j -lt $len -and $rawLine[$j] -eq 'm') {
                        $params = $rawLine.Substring($i + 2, $j - ($i + 2))
                        $currentStyle = [PsterminalUiText]::ApplySgrParams($currentStyle, $params)
                    }
                    $i = $j + 1
                    continue
                }
                $null = $textBuf.Append($rawLine[$i])
                $i++
            }

            if ($textBuf.Length -gt 0) {
                $line.Spans.Add([PsterminalUiSpan]::Styled($textBuf.ToString(), $currentStyle.Clone()))
            }
            $t.Lines.Add($line)
        }
        return $t
    }

    hidden static [PsterminalUiStyle] ApplySgrParams([PsterminalUiStyle]$style, [string]$paramStr) {
        if ([string]::IsNullOrWhiteSpace($paramStr)) {
            return [PsterminalUiStyle]::Default()
        }
        $s = $style.Clone()
        $parts = $paramStr.Split(';')
        $idx = 0
        while ($idx -lt $parts.Length) {
            $code = 0
            if (-not [int]::TryParse($parts[$idx], [ref]$code)) { $idx++; continue }
            switch ($code) {
                0 { $s = [PsterminalUiStyle]::Default() }
                1 { $s = $s.WithModifier([PsterminalUiModifier]::Bold) }
                2 { $s = $s.WithModifier([PsterminalUiModifier]::Dim) }
                3 { $s = $s.WithModifier([PsterminalUiModifier]::Italic) }
                4 { $s = $s.WithModifier([PsterminalUiModifier]::Underlined) }
                5 { $s = $s.WithModifier([PsterminalUiModifier]::SlowBlink) }
                7 { $s = $s.WithModifier([PsterminalUiModifier]::Reversed) }
                8 { $s = $s.WithModifier([PsterminalUiModifier]::Hidden) }
                9 { $s = $s.WithModifier([PsterminalUiModifier]::CrossedOut) }
                22 { $s = $s.WithoutModifier([PsterminalUiModifier]::Bold).WithoutModifier([PsterminalUiModifier]::Dim) }
                23 { $s = $s.WithoutModifier([PsterminalUiModifier]::Italic) }
                24 { $s = $s.WithoutModifier([PsterminalUiModifier]::Underlined) }
                25 { $s = $s.WithoutModifier([PsterminalUiModifier]::SlowBlink) }
                27 { $s = $s.WithoutModifier([PsterminalUiModifier]::Reversed) }
                28 { $s = $s.WithoutModifier([PsterminalUiModifier]::Hidden) }
                29 { $s = $s.WithoutModifier([PsterminalUiModifier]::CrossedOut) }
                30 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)) }
                31 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Red)) }
                32 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Green)) }
                33 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Yellow)) }
                34 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Blue)) }
                35 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Magenta)) }
                36 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)) }
                37 { $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Gray)) }
                39 { $s = $s.WithFg([PsterminalUiColor]::Reset()) }
                40 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)) }
                41 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Red)) }
                42 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Green)) }
                43 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Yellow)) }
                44 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Blue)) }
                45 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Magenta)) }
                46 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)) }
                47 { $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Gray)) }
                49 { $s = $s.WithBg([PsterminalUiColor]::Reset()) }
                { $_ -ge 90 -and $_ -le 97 } {
                    $s = $s.WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]($code - 90 + [int][PsterminalUiColorKind]::DarkGray)))
                }
                { $_ -ge 100 -and $_ -le 107 } {
                    $s = $s.WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]($code - 100 + [int][PsterminalUiColorKind]::DarkGray)))
                }
                38 {
                    if ($idx + 2 -lt $parts.Length -and $parts[$idx + 1] -eq '5') {
                        $c = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $s = $s.WithFg([PsterminalUiColor]::Indexed($c))
                        $idx += 2
                    }
                    elseif ($idx + 4 -lt $parts.Length -and $parts[$idx + 1] -eq '2') {
                        $r = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $g = [byte][Math]::Clamp([int]$parts[$idx + 3], 0, 255)
                        $b = [byte][Math]::Clamp([int]$parts[$idx + 4], 0, 255)
                        $s = $s.WithFg([PsterminalUiColor]::Rgb($r, $g, $b))
                        $idx += 4
                    }
                }
                48 {
                    if ($idx + 2 -lt $parts.Length -and $parts[$idx + 1] -eq '5') {
                        $c = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $s = $s.WithBg([PsterminalUiColor]::Indexed($c))
                        $idx += 2
                    }
                    elseif ($idx + 4 -lt $parts.Length -and $parts[$idx + 1] -eq '2') {
                        $r = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $g = [byte][Math]::Clamp([int]$parts[$idx + 3], 0, 255)
                        $b = [byte][Math]::Clamp([int]$parts[$idx + 4], 0, 255)
                        $s = $s.WithBg([PsterminalUiColor]::Rgb($r, $g, $b))
                        $idx += 4
                    }
                }
            }
            $idx++
        }
        return $s
    }

    [int] Height() {
        return $this.Lines.Count
    }

    [int] Width() {
        $maxW = 0
        foreach ($line in $this.Lines) {
            $w = $line.Width()
            if ($w -gt $maxW) { $maxW = $w }
        }
        return $maxW
    }

    [PsterminalUiText] WithStyle([PsterminalUiStyle]$style) {
        if ($null -ne $style) { $this.Style = $style }
        return $this
    }

    [PsterminalUiText] WithAlignment([PsterminalUiAlignment]$alignment) {
        $this.HasAlignment = $true
        $this.Alignment = $alignment
        return $this
    }
}

# Text reflow helper for Paragraph wrapping & truncation
class PsterminalUiTextReflow {
    static [System.Collections.Generic.List[hashtable]] WrapLines(
        [PsterminalUiText]$text,
        [int]$maxWidth,
        [bool]$trim,
        [PsterminalUiAlignment]$defaultAlignment
    ) {
        $output = [System.Collections.Generic.List[hashtable]]::new()
        if ($null -eq $text -or $maxWidth -le 0) { return $output }

        foreach ($line in $text.Lines) {
            $align = if ($line.HasAlignment) { $line.Alignment } elseif ($text.HasAlignment) { $text.Alignment } else { $defaultAlignment }
            $graphemes = $line.StyledGraphemes($text.Style)

            if ($graphemes.Count -eq 0) {
                $output.Add(@{ Graphemes = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new(); Width = 0; Alignment = $align })
                continue
            }

            $currentLine = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
            $lineWidth = 0
            $pendingWord = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
            $wordWidth = 0
            $pendingWs = [System.Collections.Generic.Queue[PsterminalUiStyledGrapheme]]::new()
            $wsWidth = 0
            $nonWsPrev = $false

            foreach ($g in $graphemes) {
                if ($g.Width -gt $maxWidth) { continue }
                $isWs = $g.IsWhitespace
                $wordFound = $nonWsPrev -and $isWs
                $emptyLine = ($lineWidth -eq 0)
                $trimmedOverflow = $emptyLine -and $trim -and (($wordWidth + $g.Width) -gt $maxWidth)
                $wsOverflow = $emptyLine -and $trim -and (($wsWidth + $g.Width) -gt $maxWidth)
                $untrimmedOverflow = $emptyLine -and (-not $trim) -and (($wordWidth + $wsWidth + $g.Width) -gt $maxWidth)

                if ($wordFound -or $trimmedOverflow -or $wsOverflow -or $untrimmedOverflow) {
                    if ((-not $emptyLine) -or (-not $trim)) {
                        while ($pendingWs.Count -gt 0) {
                            $currentLine.Add($pendingWs.Dequeue())
                        }
                        $lineWidth += $wsWidth
                    }
                    else {
                        $pendingWs.Clear()
                    }
                    $wsWidth = 0
                    if ($pendingWord.Count -gt 0) {
                        $currentLine.AddRange($pendingWord)
                        $lineWidth += $wordWidth
                        $pendingWord.Clear()
                        $wordWidth = 0
                    }
                }

                $lineFull = $lineWidth -ge $maxWidth
                $pendingOverflow = ($g.Width -gt 0) -and (($lineWidth + $wsWidth + $wordWidth + $g.Width) -gt $maxWidth)

                if ($lineFull -or $pendingOverflow) {
                    $rem = [Math]::Max(0, $maxWidth - $lineWidth)
                    $output.Add(@{ Graphemes = $currentLine; Width = $lineWidth; Alignment = $align })
                    $currentLine = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
                    $lineWidth = 0

                    while ($pendingWs.Count -gt 0) {
                        $front = $pendingWs.Peek()
                        if ($front.Width -gt $rem) { break }
                        $wsWidth -= $front.Width
                        $rem -= $front.Width
                        $null = $pendingWs.Dequeue()
                    }

                    if ($isWs -and $pendingWs.Count -eq 0) {
                        $nonWsPrev = $false
                        continue
                    }

                    if ($wordWidth -gt 0 -and ($wordWidth + $g.Width) -gt $maxWidth) {
                        $output.Add(@{ Graphemes = $pendingWord; Width = $wordWidth; Alignment = $align })
                        $pendingWord = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
                        $wordWidth = 0
                    }
                }

                if ($isWs) {
                    $wsWidth += $g.Width
                    $pendingWs.Enqueue($g)
                }
                else {
                    $wordWidth += $g.Width
                    $pendingWord.Add($g)
                }
                $nonWsPrev = -not $isWs
            }

            if ($currentLine.Count -eq 0 -and $pendingWord.Count -eq 0 -and $pendingWs.Count -gt 0 -and $trim) {
                $output.Add(@{ Graphemes = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new(); Width = 0; Alignment = $align })
            }
            if ($currentLine.Count -gt 0 -or (-not $trim)) {
                while ($pendingWs.Count -gt 0) {
                    $currentLine.Add($pendingWs.Dequeue())
                }
                $lineWidth += $wsWidth
            }
            if ($pendingWord.Count -gt 0) {
                $currentLine.AddRange($pendingWord)
                $lineWidth += $wordWidth
            }

            if ($currentLine.Count -gt 0 -or $output.Count -eq 0) {
                $output.Add(@{ Graphemes = $currentLine; Width = $lineWidth; Alignment = $align })
            }
        }
        return $output
    }

    static [System.Collections.Generic.List[hashtable]] TruncateLines(
        [PsterminalUiText]$text,
        [int]$maxWidth,
        [int]$horizontalOffset,
        [PsterminalUiAlignment]$defaultAlignment
    ) {
        $output = [System.Collections.Generic.List[hashtable]]::new()
        if ($null -eq $text -or $maxWidth -le 0) { return $output }

        foreach ($line in $text.Lines) {
            $align = if ($line.HasAlignment) { $line.Alignment } elseif ($text.HasAlignment) { $text.Alignment } else { $defaultAlignment }
            $graphemes = $line.StyledGraphemes($text.Style)
            $lineOut = [System.Collections.Generic.List[PsterminalUiStyledGrapheme]]::new()
            $skipped = 0
            $width = 0

            foreach ($g in $graphemes) {
                if ($skipped -lt $horizontalOffset) {
                    $skipped += $g.Width
                    continue
                }
                if ($width + $g.Width -gt $maxWidth) { break }
                $lineOut.Add($g)
                $width += $g.Width
            }
            $output.Add(@{ Graphemes = $lineOut; Width = $width; Alignment = $align })
        }
        return $output
    }
}
