# Public Text, Span, Line, Unicode width, and ANSI parsing cmdlets

function New-PSTUISpan {
    <#
    .SYNOPSIS
        Creates a styled text span.
    .DESCRIPTION
        A PstuiSpan represents a contiguous segment of text sharing a single style.
    .PARAMETER Content
        String content of the span.
    .PARAMETER Style
        Style applied to the span.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiSpan
    .EXAMPLE
        New-PSTUISpan -Content 'Online' -Style (New-PSTUIStyle -Foreground Green -Bold)
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiSpan])]
    param(
        [Parameter(Position = 0)]
        [string]$Content = '',

        [Parameter(Position = 1)]
        [PstuiStyle]$Style
    )

    return [PstuiSpan]::new($Content, $Style)
}

function New-PSTUILine {
    <#
    .SYNOPSIS
        Creates a PstuiLine composed of one or more spans or strings.
    .DESCRIPTION
        Constructs a single line of rich text with optional alignment and base style.
    .PARAMETER Spans
        Array of PstuiSpan or string items.
    .PARAMETER Style
        Line-level style inherited by child spans.
    .PARAMETER Alignment
        Horizontal text alignment (Left, Center, Right).
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiLine
    .EXAMPLE
        New-PSTUILine -Spans @((New-PSTUISpan 'Status: '), (New-PSTUISpan 'OK' (New-PSTUIStyle -Foreground Green)))
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiLine])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Spans = @(),

        [Parameter()]
        [PstuiStyle]$Style,

        [Parameter()]
        [Nullable[PstuiAlignment]]$Alignment
    )

    $line = [PstuiLine]::From($Spans)
    if ($null -ne $Style) { $null = $line.WithStyle($Style) }
    if ($null -ne $Alignment) { $null = $line.WithAlignment([PstuiAlignment]$Alignment) }
    return $line
}

function New-PSTUIText {
    <#
    .SYNOPSIS
        Creates a multi-line PstuiText object.
    .DESCRIPTION
        Constructs rich multi-line text from raw strings, lines, or spans with optional alignment and style.
    .PARAMETER Content
        String, PstuiLine, PstuiSpan, or array of lines.
    .PARAMETER Style
        Text-level base style.
    .PARAMETER Alignment
        Text alignment applied to lines without explicit alignment.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PstuiText
    .EXAMPLE
        New-PSTUIText -Content "Line 1`nLine 2" -Alignment Center
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiText])]
    param(
        [Parameter(Position = 0)]
        [object]$Content = '',

        [Parameter()]
        [PstuiStyle]$Style,

        [Parameter()]
        [Nullable[PstuiAlignment]]$Alignment
    )

    $text = [PstuiText]::From($Content)
    if ($null -ne $Style) { $null = $text.WithStyle($Style) }
    if ($null -ne $Alignment) { $null = $text.WithAlignment([PstuiAlignment]$Alignment) }
    return $text
}

function Get-PSTUIStringWidth {
    <#
    .SYNOPSIS
        Measures the display width of a string in terminal columns.
    .DESCRIPTION
        Computes Unicode grapheme cluster terminal column width accounting for combining marks,
        East Asian wide characters, and emoji.
    .PARAMETER Text
        String to measure.
    .INPUTS
        String (Text)
    .OUTPUTS
        System.Int32
    .EXAMPLE
        Get-PSTUIStringWidth -Text 'Hello 世界'
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [AllowEmptyString()]
        [string]$Text
    )

    process {
        return [PstuiUnicode]::GetDisplayWidth($Text)
    }
}

function ConvertFrom-PSTUIAnsi {
    <#
    .SYNOPSIS
        Converts a string containing ANSI SGR escape sequences into a styled PstuiText object.
    .DESCRIPTION
        Parses SGR color and modifier escape sequences into structured PstuiSpan and PstuiLine objects
        safe for rendering in PSTUI buffers.
    .PARAMETER Text
        ANSI-encoded string.
    .INPUTS
        String (Text)
    .OUTPUTS
        PstuiText
    .EXAMPLE
        ConvertFrom-PSTUIAnsi -Text "`e[32mSuccess`e[0m"
    .NOTES
        Module: PSTUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTUI
    #>
    [CmdletBinding()]
    [OutputType([PstuiText])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [AllowEmptyString()]
        [string]$Text
    )

    process {
        return [PstuiText]::FromAnsi($Text)
    }
}
