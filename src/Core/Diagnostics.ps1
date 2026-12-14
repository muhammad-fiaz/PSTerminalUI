# Internal diagnostics ring buffer and structured error helpers

$script:PSTerminalUIDiagnosticQueue = [System.Collections.Generic.Queue[PSCustomObject]]::new()
$script:PSTerminalUIDiagnosticMaxEntries = 512
$script:PSTerminalUIDiagnosticMinLevel = [PsterminalUiDiagnosticLevel]::Info
$script:PSTerminalUIDiagnosticLock = [object]::new()

function Write-PSTerminalUIDiagnosticInternal {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Category,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Message,

        [Parameter()]
        [PsterminalUiDiagnosticLevel]$Level = [PsterminalUiDiagnosticLevel]::Info,

        [Parameter()]
        [hashtable]$Data
    )

    if ($Level -lt $script:PSTerminalUIDiagnosticMinLevel) {
        return
    }

    $entry = [PSCustomObject]@{
        PSTypeName = 'PSTerminalUI.DiagnosticEntry'
        Timestamp  = [System.DateTimeOffset]::UtcNow
        Level      = $Level
        Category   = $Category
        Message    = $Message
        Data       = if ($null -ne $Data) { $Data.Clone() } else { @{} }
    }

    [System.Threading.Monitor]::Enter($script:PSTerminalUIDiagnosticLock)
    try {
        while ($script:PSTerminalUIDiagnosticQueue.Count -ge $script:PSTerminalUIDiagnosticMaxEntries) {
            $null = $script:PSTerminalUIDiagnosticQueue.Dequeue()
        }
        $script:PSTerminalUIDiagnosticQueue.Enqueue($entry)
    }
    finally {
        [System.Threading.Monitor]::Exit($script:PSTerminalUIDiagnosticLock)
    }
}

function New-PSTerminalUIErrorRecord {
    [CmdletBinding()]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Message,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$ErrorId = 'PSTerminalUI.RuntimeError',

        [Parameter()]
        [System.Management.Automation.ErrorCategory]$Category = [System.Management.Automation.ErrorCategory]::InvalidOperation,

        [Parameter()]
        [object]$TargetObject,

        [Parameter()]
        [System.Exception]$InnerException
    )

    $exception = if ($null -ne $InnerException) {
        [System.InvalidOperationException]::new($Message, $InnerException)
    }
    else {
        [System.InvalidOperationException]::new($Message)
    }

    return [System.Management.Automation.ErrorRecord]::new(
        $exception,
        $ErrorId,
        $Category,
        $TargetObject
    )
}
