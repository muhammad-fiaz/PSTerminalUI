# Public Text, Span, Line, Unicode width, and ANSI parsing cmdlets

function New-PSTerminalUISpan {
    <#
    .SYNOPSIS
        Creates a styled text span.
    .DESCRIPTION
        A PsterminalUiSpan represents a contiguous segment of text sharing a single style.
    .PARAMETER Content
        String content of the span.
    .PARAMETER Style
        Style applied to the span.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiSpan
    .EXAMPLE
        New-PSTerminalUISpan -Content 'Online' -Style (New-PSTerminalUIStyle -Foreground Green -Bold)
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiSpan])]
    param(
        [Parameter(Position = 0)]
        [string]$Content = '',

        [Parameter(Position = 1)]
        [PsterminalUiStyle]$Style
    )

    return [PsterminalUiSpan]::new($Content, $Style)
}

function New-PSTerminalUILine {
    <#
    .SYNOPSIS
        Creates a PsterminalUiLine composed of one or more spans or strings.
    .DESCRIPTION
        Constructs a single line of rich text with optional alignment and base style.
    .PARAMETER Spans
        Array of PsterminalUiSpan or string items.
    .PARAMETER Style
        Line-level style inherited by child spans.
    .PARAMETER Alignment
        Horizontal text alignment (Left, Center, Right).
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiLine
    .EXAMPLE
        New-PSTerminalUILine -Spans @((New-PSTerminalUISpan 'Status: '), (New-PSTerminalUISpan 'OK' (New-PSTerminalUIStyle -Foreground Green)))
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiLine])]
    param(
        [Parameter(Position = 0)]
        [object[]]$Spans = @(),

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [Nullable[PsterminalUiAlignment]]$Alignment
    )

    $line = [PsterminalUiLine]::From($Spans)
    if ($null -ne $Style) { $null = $line.WithStyle($Style) }
    if ($null -ne $Alignment) { $null = $line.WithAlignment([PsterminalUiAlignment]$Alignment) }
    return $line
}

function New-PSTerminalUIText {
    <#
    .SYNOPSIS
        Creates a multi-line PsterminalUiText object.
    .DESCRIPTION
        Constructs rich multi-line text from raw strings, lines, or spans with optional alignment and style.
    .PARAMETER Content
        String, PsterminalUiLine, PsterminalUiSpan, or array of lines.
    .PARAMETER Style
        Text-level base style.
    .PARAMETER Alignment
        Text alignment applied to lines without explicit alignment.
    .INPUTS
        None. You cannot pipe objects to this cmdlet.
    .OUTPUTS
        PsterminalUiText
    .EXAMPLE
        New-PSTerminalUIText -Content "Line 1`nLine 2" -Alignment Center
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiText])]
    param(
        [Parameter(Position = 0)]
        [object]$Content = '',

        [Parameter()]
        [PsterminalUiStyle]$Style,

        [Parameter()]
        [Nullable[PsterminalUiAlignment]]$Alignment
    )

    $text = [PsterminalUiText]::From($Content)
    if ($null -ne $Style) { $null = $text.WithStyle($Style) }
    if ($null -ne $Alignment) { $null = $text.WithAlignment([PsterminalUiAlignment]$Alignment) }
    return $text
}

function Get-PSTerminalUIStringWidth {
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
        Get-PSTerminalUIStringWidth -Text 'Hello 世界'
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [AllowEmptyString()]
        [string]$Text
    )

    process {
        return [PsterminalUiUnicode]::GetDisplayWidth($Text)
    }
}

function ConvertFrom-PSTerminalUIAnsi {
    <#
    .SYNOPSIS
        Converts a string containing ANSI SGR escape sequences into a styled PsterminalUiText object.
    .DESCRIPTION
        Parses SGR color and modifier escape sequences into structured PsterminalUiSpan and PsterminalUiLine objects
        safe for rendering in PSTerminalUI buffers.
    .PARAMETER Text
        ANSI-encoded string.
    .INPUTS
        String (Text)
    .OUTPUTS
        PsterminalUiText
    .EXAMPLE
        ConvertFrom-PSTerminalUIAnsi -Text "`e[32mSuccess`e[0m"
    .NOTES
        Module: PSTerminalUI | License: MIT | PowerShell 7.4+
    .LINK
        https://muhammad-fiaz.github.io/PSTerminalUI/api/text
    .LINK
        https://github.com/muhammad-fiaz/PSTerminalUI
    #>
    [CmdletBinding()]
    [OutputType([PsterminalUiText])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [AllowEmptyString()]
        [string]$Text
    )

    process {
        return [PsterminalUiText]::FromAnsi($Text)
    }
}
