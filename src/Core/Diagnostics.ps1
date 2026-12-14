# Internal diagnostics ring buffer and structured error helpers

$script:PSTUIDiagnosticQueue = [System.Collections.Generic.Queue[PSCustomObject]]::new()
$script:PSTUIDiagnosticMaxEntries = 512
$script:PSTUIDiagnosticMinLevel = [PstuiDiagnosticLevel]::Info
$script:PSTUIDiagnosticLock = [object]::new()

function Write-PSTUIDiagnosticInternal {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Category,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Message,

        [Parameter()]
        [PstuiDiagnosticLevel]$Level = [PstuiDiagnosticLevel]::Info,

        [Parameter()]
        [hashtable]$Data
    )

    if ($Level -lt $script:PSTUIDiagnosticMinLevel) {
        return
    }

    $entry = [PSCustomObject]@{
        PSTypeName = 'PSTUI.DiagnosticEntry'
        Timestamp  = [System.DateTimeOffset]::UtcNow
        Level      = $Level
        Category   = $Category
        Message    = $Message
        Data       = if ($null -ne $Data) { $Data.Clone() } else { @{} }
    }

    [System.Threading.Monitor]::Enter($script:PSTUIDiagnosticLock)
    try {
        while ($script:PSTUIDiagnosticQueue.Count -ge $script:PSTUIDiagnosticMaxEntries) {
            $null = $script:PSTUIDiagnosticQueue.Dequeue()
        }
        $script:PSTUIDiagnosticQueue.Enqueue($entry)
    }
    finally {
        [System.Threading.Monitor]::Exit($script:PSTUIDiagnosticLock)
    }
}

function New-PSTUIErrorRecord {
    [CmdletBinding()]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Message,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$ErrorId = 'PSTUI.RuntimeError',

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
