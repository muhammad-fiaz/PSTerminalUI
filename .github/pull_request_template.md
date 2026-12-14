## Summary

<!-- What does this pull request change, and why is this change needed? -->

## Related Issues

<!-- Link related issues and use closing keywords where applicable (for example: Closes #123). -->

## Changes

<!-- Summarize implementation details, architectural or public API changes, and any breaking changes. -->

## Testing

<!-- Describe how these changes were verified across relevant environments: -->

- [ ] Pester test suite (`Invoke-Pester -Path .\tests -Output Detailed`)
- [ ] Static analysis (`Invoke-ScriptAnalyzer -Path .\PSTerminalUI.psd1, .\PSTerminalUI.psm1, .\src -Recurse -Settings .\PSScriptAnalyzerSettings.psd1`)
- [ ] Documentation build (`bun run docs:build` inside `docs/`, if applicable)
- [ ] Example scripts executed or smoke-tested (if applicable)
- [ ] Manual interactive terminal verification (if applicable)

**Verification Environment:**

- PowerShell version(s):
- Operating system(s):
- Terminal emulator(s):

## Documentation

<!-- Summarize any documentation or comment-based help updates, or note if none are required. -->

- [ ] New or updated public cmdlets include complete comment-based help (`Get-Help <CmdletName> -Full`)
- [ ] Relevant Markdown guides / API docs under `docs/` and runnable scripts under `examples/` are updated (if applicable)
- [ ] All code examples use real, exported PSTerminalUI public APIs

## Compatibility

<!-- Note minimum PowerShell version impact, cross-platform behavior (Windows/Linux/macOS), terminal fallback considerations, and verify whether any dependencies changed. -->

- Minimum PowerShell version affected: `7.4+`
- Platform impact (Windows / Linux / macOS):
- Terminal / capability impact:
- Runtime dependencies introduced: None expected

## Checklist

- [ ] I have read the [contributing guidelines](./CONTRIBUTING.md).
- [ ] My changes follow PSTerminalUI coding conventions and pass strict-mode requirements.
- [ ] I have added or updated tests covering the new behavior or bug fix.
- [ ] All relevant Pester tests pass.
- [ ] PSScriptAnalyzer reports no new relevant issues.
- [ ] I have updated documentation where necessary.
- [ ] All code examples use real, supported public APIs.
- [ ] I have checked cross-platform compatibility where applicable.
- [ ] I have considered backward compatibility.
- [ ] I have not introduced unnecessary dependencies.
- [ ] I have reviewed the diff to ensure no unrelated changes or generated artifacts are included.
