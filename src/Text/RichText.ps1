# Rich text primitives: StyledGrapheme, Span, Line, Text, and ANSI sequence parsing

class PstuiStyledGrapheme {
    [string]$Symbol
    [PstuiStyle]$Style
    [int]$Width
    [bool]$IsWhitespace

    PstuiStyledGrapheme([string]$symbol, [PstuiStyle]$style, [int]$width) {
        $this.Symbol = $symbol
        $this.Style = $style
        $this.Width = $width
        $this.IsWhitespace = [string]::IsNullOrWhiteSpace($symbol) -and ($symbol -ne '')
    }
}

class PstuiSpan {
    [string]$Content
    [PstuiStyle]$Style

    PstuiSpan() {
        $this.Content = ''
        $this.Style = [PstuiStyle]::Default()
    }

    PstuiSpan([string]$content) {
        $this.Content = if ($null -eq $content) { '' } else { $content }
        $this.Style = [PstuiStyle]::Default()
    }

    PstuiSpan([string]$content, [PstuiStyle]$style) {
        $this.Content = if ($null -eq $content) { '' } else { $content }
        $this.Style = if ($null -eq $style) { [PstuiStyle]::Default() } else { $style }
    }

    static [PstuiSpan] Raw([string]$content) {
        return [PstuiSpan]::new($content)
    }

    static [PstuiSpan] Styled([string]$content, [PstuiStyle]$style) {
        return [PstuiSpan]::new($content, $style)
    }

    [int] Width() {
        return [PstuiUnicode]::GetDisplayWidth($this.Content)
    }

    [System.Collections.Generic.List[PstuiStyledGrapheme]] StyledGraphemes([PstuiStyle]$baseStyle) {
        $resolved = if ($null -eq $baseStyle) { $this.Style } else { $baseStyle.Patch($this.Style) }
        $list = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
        if ([string]::IsNullOrEmpty($this.Content)) { return $list }

        if ([PstuiUnicode]::IsAsciiPrintable($this.Content)) {
            $list.Capacity = $this.Content.Length
            for ($i = 0; $i -lt $this.Content.Length; $i++) {
                $ch = $this.Content.Substring($i, 1)
                $list.Add([PstuiStyledGrapheme]::new($ch, $resolved, 1))
            }
            return $list
        }

        $enum = [System.Globalization.StringInfo]::GetTextElementEnumerator($this.Content)
        while ($enum.MoveNext()) {
            $g = $enum.GetTextElement()
            if ([PstuiUnicode]::ContainsControl($g)) { continue }
            $w = [PstuiUnicode]::GetGraphemeWidth($g)
            $list.Add([PstuiStyledGrapheme]::new($g, $resolved, $w))
        }
        return $list
    }
}

class PstuiLine {
    [System.Collections.Generic.List[PstuiSpan]]$Spans
    [PstuiStyle]$Style
    [bool]$HasAlignment
    [PstuiAlignment]$Alignment

    PstuiLine() {
        $this.Spans = [System.Collections.Generic.List[PstuiSpan]]::new()
        $this.Style = [PstuiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PstuiAlignment]::Left
    }

    PstuiLine([string]$text) {
        $this.Spans = [System.Collections.Generic.List[PstuiSpan]]::new()
        $this.Style = [PstuiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PstuiAlignment]::Left
        if (-not [string]::IsNullOrEmpty($text)) {
            $clean = $text -replace "(`r`n|`n|`r)", ''
            if ($clean.Length -gt 0) {
                $this.Spans.Add([PstuiSpan]::Raw($clean))
            }
        }
    }

    PstuiLine([PstuiSpan[]]$spans) {
        $this.Spans = [System.Collections.Generic.List[PstuiSpan]]::new()
        $this.Style = [PstuiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PstuiAlignment]::Left
        if ($null -ne $spans) {
            foreach ($s in $spans) {
                if ($null -ne $s) { $this.Spans.Add($s) }
            }
        }
    }

    static [PstuiLine] From([object]$value) {
        if ($null -eq $value) { return [PstuiLine]::new() }
        if ($value -is [PstuiLine]) { return $value }
        if ($value -is [PstuiSpan]) { return [PstuiLine]::new(@($value)) }
        if ($value -is [System.Collections.IEnumerable] -and $value -isnot [string]) {
            $line = [PstuiLine]::new()
            foreach ($item in $value) {
                if ($item -is [PstuiSpan]) { $line.Spans.Add($item) }
                elseif ($null -ne $item) { $line.Spans.Add([PstuiSpan]::Raw([string]$item)) }
            }
            return $line
        }
        return [PstuiLine]::new([string]$value)
    }

    [PstuiLine] WithStyle([PstuiStyle]$style) {
        if ($null -ne $style) { $this.Style = $style }
        return $this
    }

    [PstuiLine] WithAlignment([PstuiAlignment]$alignment) {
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

    [System.Collections.Generic.List[PstuiStyledGrapheme]] StyledGraphemes([PstuiStyle]$baseStyle) {
        $lineStyle = if ($null -eq $baseStyle) { $this.Style } else { $baseStyle.Patch($this.Style) }
        $list = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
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

class PstuiText {
    [System.Collections.Generic.List[PstuiLine]]$Lines
    [PstuiStyle]$Style
    [bool]$HasAlignment
    [PstuiAlignment]$Alignment

    PstuiText() {
        $this.Lines = [System.Collections.Generic.List[PstuiLine]]::new()
        $this.Style = [PstuiStyle]::Default()
        $this.HasAlignment = $false
        $this.Alignment = [PstuiAlignment]::Left
    }

    static [PstuiText] Raw([string]$content) {
        $t = [PstuiText]::new()
        if ($null -eq $content) { return $t }
        if ($content -eq '') {
            $t.Lines.Add([PstuiLine]::new(''))
            return $t
        }
        $normalized = $content.Replace("`r`n", "`n").Replace("`r", "`n")
        $rawLines = $normalized.Split([char]"`n")
        foreach ($rl in $rawLines) {
            $t.Lines.Add([PstuiLine]::new($rl))
        }
        return $t
    }

    static [PstuiText] Styled([string]$content, [PstuiStyle]$style) {
        $t = [PstuiText]::Raw($content)
        if ($null -ne $style) { $t.Style = $style }
        return $t
    }

    static [PstuiText] From([object]$value) {
        if ($null -eq $value) { return [PstuiText]::new() }
        if ($value -is [PstuiText]) { return $value }
        if ($value -is [PstuiLine]) {
            $t = [PstuiText]::new()
            $t.Lines.Add($value)
            return $t
        }
        if ($value -is [PstuiSpan]) {
            $t = [PstuiText]::new()
            $t.Lines.Add([PstuiLine]::new(@($value)))
            return $t
        }
        if ($value -is [System.Collections.IEnumerable] -and $value -isnot [string]) {
            $t = [PstuiText]::new()
            foreach ($item in $value) {
                $t.Lines.Add([PstuiLine]::From($item))
            }
            return $t
        }
        return [PstuiText]::Raw([string]$value)
    }

    static [PstuiText] FromAnsi([string]$ansiString) {
        $t = [PstuiText]::new()
        if ([string]::IsNullOrEmpty($ansiString)) { return $t }

        $normalized = $ansiString.Replace("`r`n", "`n").Replace("`r", "`n")
        $esc = [char]0x1B
        $currentStyle = [PstuiStyle]::Default()

        foreach ($rawLine in $normalized.Split([char]"`n")) {
            $line = [PstuiLine]::new()
            $i = 0
            $len = $rawLine.Length
            $textBuf = [System.Text.StringBuilder]::new()

            while ($i -lt $len) {
                if ($rawLine[$i] -eq $esc -and ($i + 1) -lt $len -and $rawLine[$i + 1] -eq '[') {
                    if ($textBuf.Length -gt 0) {
                        $line.Spans.Add([PstuiSpan]::Styled($textBuf.ToString(), $currentStyle.Clone()))
                        $null = $textBuf.Clear()
                    }
                    $j = $i + 2
                    while ($j -lt $len -and ([int]$rawLine[$j] -lt 0x40 -or [int]$rawLine[$j] -gt 0x7E)) {
                        $j++
                    }
                    if ($j -lt $len -and $rawLine[$j] -eq 'm') {
                        $params = $rawLine.Substring($i + 2, $j - ($i + 2))
                        $currentStyle = [PstuiText]::ApplySgrParams($currentStyle, $params)
                    }
                    $i = $j + 1
                    continue
                }
                $null = $textBuf.Append($rawLine[$i])
                $i++
            }

            if ($textBuf.Length -gt 0) {
                $line.Spans.Add([PstuiSpan]::Styled($textBuf.ToString(), $currentStyle.Clone()))
            }
            $t.Lines.Add($line)
        }
        return $t
    }

    hidden static [PstuiStyle] ApplySgrParams([PstuiStyle]$style, [string]$paramStr) {
        if ([string]::IsNullOrWhiteSpace($paramStr)) {
            return [PstuiStyle]::Default()
        }
        $s = $style.Clone()
        $parts = $paramStr.Split(';')
        $idx = 0
        while ($idx -lt $parts.Length) {
            $code = 0
            if (-not [int]::TryParse($parts[$idx], [ref]$code)) { $idx++; continue }
            switch ($code) {
                0 { $s = [PstuiStyle]::Default() }
                1 { $s = $s.WithModifier([PstuiModifier]::Bold) }
                2 { $s = $s.WithModifier([PstuiModifier]::Dim) }
                3 { $s = $s.WithModifier([PstuiModifier]::Italic) }
                4 { $s = $s.WithModifier([PstuiModifier]::Underlined) }
                5 { $s = $s.WithModifier([PstuiModifier]::SlowBlink) }
                7 { $s = $s.WithModifier([PstuiModifier]::Reversed) }
                8 { $s = $s.WithModifier([PstuiModifier]::Hidden) }
                9 { $s = $s.WithModifier([PstuiModifier]::CrossedOut) }
                22 { $s = $s.WithoutModifier([PstuiModifier]::Bold).WithoutModifier([PstuiModifier]::Dim) }
                23 { $s = $s.WithoutModifier([PstuiModifier]::Italic) }
                24 { $s = $s.WithoutModifier([PstuiModifier]::Underlined) }
                25 { $s = $s.WithoutModifier([PstuiModifier]::SlowBlink) }
                27 { $s = $s.WithoutModifier([PstuiModifier]::Reversed) }
                28 { $s = $s.WithoutModifier([PstuiModifier]::Hidden) }
                29 { $s = $s.WithoutModifier([PstuiModifier]::CrossedOut) }
                30 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Black)) }
                31 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Red)) }
                32 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Green)) }
                33 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Yellow)) }
                34 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Blue)) }
                35 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Magenta)) }
                36 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan)) }
                37 { $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]::Gray)) }
                39 { $s = $s.WithFg([PstuiColor]::Reset()) }
                40 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Black)) }
                41 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Red)) }
                42 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Green)) }
                43 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Yellow)) }
                44 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Blue)) }
                45 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Magenta)) }
                46 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Cyan)) }
                47 { $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]::Gray)) }
                49 { $s = $s.WithBg([PstuiColor]::Reset()) }
                { $_ -ge 90 -and $_ -le 97 } {
                    $s = $s.WithFg([PstuiColor]::Named([PstuiColorKind]($code - 90 + [int][PstuiColorKind]::DarkGray)))
                }
                { $_ -ge 100 -and $_ -le 107 } {
                    $s = $s.WithBg([PstuiColor]::Named([PstuiColorKind]($code - 100 + [int][PstuiColorKind]::DarkGray)))
                }
                38 {
                    if ($idx + 2 -lt $parts.Length -and $parts[$idx + 1] -eq '5') {
                        $c = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $s = $s.WithFg([PstuiColor]::Indexed($c))
                        $idx += 2
                    }
                    elseif ($idx + 4 -lt $parts.Length -and $parts[$idx + 1] -eq '2') {
                        $r = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $g = [byte][Math]::Clamp([int]$parts[$idx + 3], 0, 255)
                        $b = [byte][Math]::Clamp([int]$parts[$idx + 4], 0, 255)
                        $s = $s.WithFg([PstuiColor]::Rgb($r, $g, $b))
                        $idx += 4
                    }
                }
                48 {
                    if ($idx + 2 -lt $parts.Length -and $parts[$idx + 1] -eq '5') {
                        $c = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $s = $s.WithBg([PstuiColor]::Indexed($c))
                        $idx += 2
                    }
                    elseif ($idx + 4 -lt $parts.Length -and $parts[$idx + 1] -eq '2') {
                        $r = [byte][Math]::Clamp([int]$parts[$idx + 2], 0, 255)
                        $g = [byte][Math]::Clamp([int]$parts[$idx + 3], 0, 255)
                        $b = [byte][Math]::Clamp([int]$parts[$idx + 4], 0, 255)
                        $s = $s.WithBg([PstuiColor]::Rgb($r, $g, $b))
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

    [PstuiText] WithStyle([PstuiStyle]$style) {
        if ($null -ne $style) { $this.Style = $style }
        return $this
    }

    [PstuiText] WithAlignment([PstuiAlignment]$alignment) {
        $this.HasAlignment = $true
        $this.Alignment = $alignment
        return $this
    }
}

# Text reflow helper for Paragraph wrapping & truncation
class PstuiTextReflow {
    static [System.Collections.Generic.List[hashtable]] WrapLines(
        [PstuiText]$text,
        [int]$maxWidth,
        [bool]$trim,
        [PstuiAlignment]$defaultAlignment
    ) {
        $output = [System.Collections.Generic.List[hashtable]]::new()
        if ($null -eq $text -or $maxWidth -le 0) { return $output }

        foreach ($line in $text.Lines) {
            $align = if ($line.HasAlignment) { $line.Alignment } elseif ($text.HasAlignment) { $text.Alignment } else { $defaultAlignment }
            $graphemes = $line.StyledGraphemes($text.Style)

            if ($graphemes.Count -eq 0) {
                $output.Add(@{ Graphemes = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new(); Width = 0; Alignment = $align })
                continue
            }

            $currentLine = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
            $lineWidth = 0
            $pendingWord = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
            $wordWidth = 0
            $pendingWs = [System.Collections.Generic.Queue[PstuiStyledGrapheme]]::new()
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
                    $currentLine = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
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
                        $pendingWord = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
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
                $output.Add(@{ Graphemes = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new(); Width = 0; Alignment = $align })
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
        [PstuiText]$text,
        [int]$maxWidth,
        [int]$horizontalOffset,
        [PstuiAlignment]$defaultAlignment
    ) {
        $output = [System.Collections.Generic.List[hashtable]]::new()
        if ($null -eq $text -or $maxWidth -le 0) { return $output }

        foreach ($line in $text.Lines) {
            $align = if ($line.HasAlignment) { $line.Alignment } elseif ($text.HasAlignment) { $text.Alignment } else { $defaultAlignment }
            $graphemes = $line.StyledGraphemes($text.Style)
            $lineOut = [System.Collections.Generic.List[PstuiStyledGrapheme]]::new()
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
