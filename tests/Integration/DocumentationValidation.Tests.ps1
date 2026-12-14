#Requires -Modules Pester

BeforeAll {
    . (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelper.ps1')
    $script:RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    Import-Module (Join-Path $script:RepoRoot 'PSTerminalUI.psd1') -Force
    $script:DocsRoot = Join-Path $script:RepoRoot 'docs'
    $script:ExportedNames = @((Get-Command -Module PSTerminalUI).Name)
    $script:AllDocsFiles = Get-ChildItem -LiteralPath $script:DocsRoot -Recurse -Filter '*.md' | Where-Object {
        $_.FullName -notlike '*\node_modules\*' -and $_.FullName -notlike '*\.vitepress\*'
    } | Sort-Object FullName
}

Describe 'Documentation Hygiene, Metadata, and Anti-Slop Quality' {
    It 'Contains zero em-dash characters across repo source, docs, examples, and metadata' {
        $emDash = [string][char]0x2014
        $files = Get-ChildItem -LiteralPath $script:RepoRoot -Recurse -File | Where-Object {
            $_.FullName -notlike '*\node_modules\*' -and
            $_.FullName -notlike '*\.vitepress\dist\*' -and
            $_.FullName -notlike '*\.vitepress\cache\*' -and
            $_.Name -ne 'bun.lock' -and
            $_.Extension -in @('.md', '.ps1', '.psm1', '.psd1', '.yml', '.yaml', '.ts', '.mts', '.json')
        }
        $bad = @()
        foreach ($f in $files) {
            $raw = Get-Content -LiteralPath $f.FullName -Raw
            if ($raw.Contains($emDash)) { $bad += $f.FullName }
        }
        $bad | Should -BeNullOrEmpty
    }

    It 'Verifies every Markdown doc page has unique title, description, and keywords frontmatter' {
        $titles = @{}
        $descriptions = @{}
        foreach ($md in $script:AllDocsFiles) {
            $raw = Get-Content -LiteralPath $md.FullName -Raw
            $fmMatch = [regex]::Match($raw, '(?ms)^---\r?\n(.*?)\r?\n---')
            $fmMatch.Success | Should -BeTrue -Because "$($md.Name) must have frontmatter"
            $fm = $fmMatch.Groups[1].Value

            $titleMatch = [regex]::Match($fm, '(?m)^title:\s*(.+)$')
            $descMatch = [regex]::Match($fm, '(?m)^description:\s*(.+)$')
            $kwMatch = [regex]::Match($fm, '(?ms)^keywords:\s*(.+)')

            $titleMatch.Success | Should -BeTrue -Because "$($md.Name) requires title"
            $descMatch.Success | Should -BeTrue -Because "$($md.Name) requires description"
            $kwMatch.Success | Should -BeTrue -Because "$($md.Name) requires keywords"

            $tVal = $titleMatch.Groups[1].Value.Trim()
            $dVal = $descMatch.Groups[1].Value.Trim()
            $titles.ContainsKey($tVal) | Should -BeFalse -Because "Duplicate title '$tVal' in $($md.FullName)"
            $descriptions.ContainsKey($dVal) | Should -BeFalse -Because "Duplicate description '$dVal' in $($md.FullName)"
            $titles[$tVal] = $md.FullName
            $descriptions[$dVal] = $md.FullName
        }
    }

    It 'Resolves all internal VitePress Markdown links cleanly with zero dead targets' {
        $broken = [System.Collections.Generic.List[string]]::new()
        foreach ($md in $script:AllDocsFiles) {
            $raw = Get-Content -LiteralPath $md.FullName -Raw
            $links = [regex]::Matches($raw, '\[[^\]]+\]\((/[^)\s#]+)(#[^)\s]+)?\)')
            foreach ($m in $links) {
                $target = $m.Groups[1].Value.TrimStart('/')
                if ([string]::IsNullOrEmpty($target) -or $target.EndsWith('/')) {
                    $diskPath = Join-Path $script:DocsRoot ($target.TrimEnd('/') + '\index.md').TrimStart('\')
                }
                else {
                    $diskPath = Join-Path $script:DocsRoot ($target + '.md')
                }
                if (-not (Test-Path -LiteralPath $diskPath)) {
                    $broken.Add("$($md.Name) -> $($m.Groups[1].Value) (expected $diskPath)")
                }
            }
        }
        $broken | Should -BeNullOrEmpty
    }
}

Describe 'Documentation PowerShell Code Block Validation' {
    It 'Validates PowerShell syntax and PSTerminalUI cmdlet names across all fenced code blocks in docs' {
        $syntaxErrors = [System.Collections.Generic.List[string]]::new()
        $unknownCmds = [System.Collections.Generic.List[string]]::new()

        foreach ($md in $script:AllDocsFiles) {
            $raw = Get-Content -LiteralPath $md.FullName -Raw
            $blocks = [regex]::Matches($raw, '(?ms)```powershell\r?\n(.*?)\r?\n```')
            foreach ($b in $blocks) {
                $code = $b.Groups[1].Value
                $errs = $null
                $ast = [System.Management.Automation.Language.Parser]::ParseInput($code, [ref]$null, [ref]$errs)
                foreach ($e in $errs) {
                    if ($e.ErrorId -ne 'TypeNotFound') {
                        $syntaxErrors.Add("$($md.Name): $($e.Message)")
                    }
                }
                # Check every invoked *-PSTerminalUI* command is genuinely exported
                $cmdAsts = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)
                foreach ($ca in $cmdAsts) {
                    $name = $ca.GetCommandName()
                    if ($null -ne $name -and $name -like '*-PSTerminalUI*') {
                        if ($name -notin $script:ExportedNames) {
                            $unknownCmds.Add("$($md.Name): unexported command '$name'")
                        }
                    }
                }
            }
        }

        $syntaxErrors | Should -BeNullOrEmpty
        $unknownCmds | Should -BeNullOrEmpty
    }

    It 'Executes complete runnable tutorial applications embedded inside docs headlessly' {
        $executedCount = 0
        foreach ($md in $script:AllDocsFiles) {
            $raw = Get-Content -LiteralPath $md.FullName -Raw
            $blocks = [regex]::Matches($raw, '(?ms)```powershell\r?\n(.*?)\r?\n```')
            foreach ($b in $blocks) {
                $code = $b.Groups[1].Value
                if ($code -match 'New-PSTerminalUIApplication' -and $code -match 'Start-PSTerminalUIApplication\s+-Application\s+\$app\b') {
                    # Run embedded full example cleanly in isolated working dir without re-importing already loaded PSTerminalUI module
                    $tb = New-PSTerminalUITestBackend -Width 100 -Height 30
                    $headless = [regex]::Replace($code, '(?m)^Import-Module.*$', "Push-Location '$($script:RepoRoot)'")
                    $headless = $headless.Replace(
                        'Start-PSTerminalUIApplication -Application $app',
                        '$app.Backend = $__docTestBackend; $app.MaxFrames = 1; try { Start-PSTerminalUIApplication -Application $app } finally { Pop-Location }'
                    )

                    $__docTestBackend = $tb
                    $sb = [scriptblock]::Create($headless)
                    { & $sb } | Should -Not -Throw -Because "Embedded app example in $($md.Name) must run cleanly"
                    $tb.IsInitialized | Should -BeFalse
                    (Export-PSTerminalUIBufferText -Source $tb).Trim().Length | Should -BeGreaterThan 0
                    $executedCount++
                }
            }
        }
        $executedCount | Should -BeGreaterOrEqual 12
    }
}
