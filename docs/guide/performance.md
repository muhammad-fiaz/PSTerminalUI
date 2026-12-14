---
title: Performance & Benchmarks
description: Optimizing rendering loops, buffer comparisons, layout caching, and running PSTerminalUI's benchmark suite.
keywords:
  - PSTerminalUI performance
  - PowerShell rendering benchmark
  - layout cache buffer diff
  - minimize VT output
---

# Performance & Benchmarks

Because PowerShell executes interpreted/JIT scriptblocks alongside .NET BCL collections, minimizing per-cell allocations and PowerShell pipeline enumeration in hot paths keeps frame updates crisp.

## Built-In Optimizations

- **ASCII Printable Fast Path**: `PsterminalUiBuffer.SetStringN` bypasses grapheme enumeration on pure printable ASCII (`0x20..0x7E`).
- **Singleton Reset Colors & Width Caching**: `PsterminalUiColor.Reset()` returns a shared immutable color instance, `PsterminalUiCell` caches grapheme width in `.CachedWidth`, and `EqualsCell` uses `[object]::ReferenceEquals` fast paths.
- **Differential ANSI Batching**: `PsterminalUiAnsiProtocol.RenderDiffBatch` elides contiguous horizontal cursor jumps and skips redundant SGR codes between cells sharing identical attributes.
- **Bounded Layout Cache**: `PsterminalUiLayout` caches split solutions (default capacity `500`) keyed by area + direction + flex + spacing + constraints.

## Running the Benchmark Suite

Measure buffer, diff, ANSI batching, layout solver, and composite dashboard throughput locally on your hardware:

```powershell
pwsh -NoProfile -File .\tests\Benchmarks\RenderBenchmark.ps1 -Iterations 100
```
