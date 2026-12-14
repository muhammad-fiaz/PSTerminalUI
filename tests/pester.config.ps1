# Shared Pester 5 configuration for local runs and CI
$config = New-PesterConfiguration
$config.Run.Path = @($PSScriptRoot)
$config.Run.PassThru = $true
$config.Output.Verbosity = 'Detailed'
$config.Filter.ExcludeTag = @()
return $config
