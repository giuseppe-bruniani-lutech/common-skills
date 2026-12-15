#requires -Version 5.1
<#
.SYNOPSIS
  Local knowledge graph of a folder (files, symbols, links). No Python/Node needed.
.EXAMPLE
  graphify.ps1 build  -Path C:\dev\proj
  graphify.ps1 update -Path C:\dev\proj
  graphify.ps1 query  -Path C:\dev\proj -Question "login session" -Budget 3000
#>
param(
  [Parameter(Mandatory, Position = 0)][ValidateSet('build', 'update', 'query', 'index', 'sync')][string]$Command,
  [string]$Path = '.',
  [string]$Question = '',
  [int]$Budget = 3000
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $Path).Path.TrimEnd('\')
$out = Join-Path $root 'graphify-out'
$graphFile = Join-Path $out 'graph.json'
$reportFile = Join-Path $out 'GRAPH_REPORT.md'

$skipDirs = '\\(\.git|node_modules|graphify-out|bin|obj|dist|build|\.venv|venv|__pycache__|\.next|target|raw)(\\|$)'
$exts = '.md', '.ps1', '.psm1', '.py', '.js', '.ts', '.tsx', '.jsx', '.cs', '.go', '.rs', '.java', '.json', '.yml', '.yaml', '.sql', '.sh', '.html', '.css'
$symRx = '^\s*(?:export\s+)?(?:default\s+)?(?:public\s+|private\s+|internal\s+|static\s+|async\s+)*(?:function|class|interface|enum|struct|trait|def|func|fn|type|record)\s+([A-Za-z_][\w-]*)'
$impRx = @(
  '(?:import|export)\s[^;\n]*?from\s+[''"]([^''"]+)[''"]',
  'require\(\s*[''"]([^''"]+)[''"]\s*\)',
  '^\s*from\s+([\w\.]+)\s+import',
  '^\s*import\s+([\w\.]+)',
  '^\s*using\s+([\w\.]+)\s*;',
  '\]\(([^)#\s]+)(?:#[^)]*)?\)',
  '\[\[([^\]|#]+)'
)

function Get-Stem([string]$s) {
  $s = ($s -replace '[\\/]+', '/').TrimEnd('/')
  $leaf = $s.Split('/')[-1].Split('.')[0]
  $leaf.ToLowerInvariant()
}

function Read-FileNode($f) {
  $rel = $f.FullName.Substring($root.Length + 1)
  $lines = [System.IO.File]::ReadAllLines($f.FullName)
  $syms = New-Object System.Collections.Generic.List[object]
  $imps = New-Object System.Collections.Generic.HashSet[string]
  $isMd = $f.Extension -eq '.md'
  $n = 0
  foreach ($l in $lines) {
    $n++
    if ($isMd) {
      if ($l -match '^(#{1,3})\s+(.+?)\s*$') { $syms.Add(@{ n = $matches[2]; l = $n }) }
    } elseif ($l -match $symRx) { $syms.Add(@{ n = $matches[1]; l = $n }) }
    foreach ($rx in $impRx) {
      foreach ($m in [regex]::Matches($l, $rx)) { [void]$imps.Add($m.Groups[1].Value) }
    }
  }
  [ordered]@{
    path = $rel; size = $f.Length; mtime = $f.LastWriteTimeUtc.Ticks
    symbols = @($syms | Select-Object -First 60); imports = @($imps)
  }
}

function Build-Graph([bool]$incremental) {
  $old = @{}
  if ($incremental -and (Test-Path $graphFile)) {
    foreach ($nd in (Get-Content $graphFile -Raw | ConvertFrom-Json).nodes) { $old[$nd.path] = $nd }
  }
  $files = Get-ChildItem -LiteralPath $root -Recurse -File -Force |
    Where-Object { $exts -contains $_.Extension.ToLowerInvariant() -and $_.Length -lt 512KB -and $_.FullName -notmatch $skipDirs }
  $cnt = @{ new = 0; changed = 0; same = 0 }
  $nodes = foreach ($f in $files) {
    $rel = $f.FullName.Substring($root.Length + 1)
    if ($old.ContainsKey($rel) -and $old[$rel].mtime -eq $f.LastWriteTimeUtc.Ticks) { $cnt.same++; $old[$rel] }
    else { if ($old.ContainsKey($rel)) { $cnt.changed++ } else { $cnt.new++ }; Read-FileNode $f }
  }
  $nodes = @($nodes)
  $removed = @($old.Keys | Where-Object { $p = $_; -not ($nodes | Where-Object { $_.path -eq $p }) }).Count
  $stems = @{}
  foreach ($nd in $nodes) {
    $s = Get-Stem $nd.path
    if (-not $stems.ContainsKey($s)) { $stems[$s] = New-Object System.Collections.Generic.List[string] }
    $stems[$s].Add($nd.path)
  }
  $edges = New-Object System.Collections.Generic.List[object]
  foreach ($nd in $nodes) {
    foreach ($i in $nd.imports) {
      $s = Get-Stem $i
      if ($stems.ContainsKey($s)) {
        foreach ($t in $stems[$s]) { if ($t -ne $nd.path) { $edges.Add(@($nd.path, $t)) } }
      }
    }
  }
  New-Item -ItemType Directory -Force $out | Out-Null
  [ordered]@{ root = $root; built = (Get-Date).ToString('s'); nodes = $nodes; edges = $edges } |
    ConvertTo-Json -Depth 8 -Compress | Set-Content -LiteralPath $graphFile -Encoding UTF8
  Write-Report $nodes $edges
  "OK: $($nodes.Count) files, $($edges.Count) edges (new $($cnt.new), changed $($cnt.changed), removed $removed, reused $($cnt.same)) -> $reportFile"
}

function Write-Report($nodes, $edges) {
  $deg = @{}
  foreach ($e in $edges) { foreach ($p in $e) { $deg[$p] = 1 + [int]$deg[$p] } }
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine("# GRAPH_REPORT - $(Split-Path $root -Leaf)")
  [void]$sb.AppendLine("Built $(Get-Date -Format s). $($nodes.Count) files, $($edges.Count) edges. Generated: do not edit.")
  [void]$sb.AppendLine()
  [void]$sb.AppendLine('## Hubs (most connected files)')
  foreach ($h in ($deg.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 12)) {
    [void]$sb.AppendLine("- $($h.Key) ($($h.Value) links)")
  }
  [void]$sb.AppendLine()
  [void]$sb.AppendLine('## Areas (by folder)')
  $groups = $nodes | Group-Object { $d = Split-Path $_.path -Parent; if ($d) { $d.Split('\')[0] } else { '.' } } | Sort-Object Count -Descending
  foreach ($g in ($groups | Select-Object -First 20)) {
    $top = ($g.Group | Sort-Object { -1 * ([int]$deg[$_.path]) } | Select-Object -First 4 | ForEach-Object { $_.path }) -join ', '
    [void]$sb.AppendLine("- $($g.Name): $($g.Count) files. Key: $top")
  }
  [void]$sb.AppendLine()
  [void]$sb.AppendLine('## How to use')
  [void]$sb.AppendLine('Query first: `graphify.ps1 query -Path <root> -Question "<words>"`. Read only the files and line ranges it returns.')
  Set-Content -LiteralPath $reportFile -Value $sb.ToString() -Encoding UTF8
}

function Query-Graph {
  if (-not (Test-Path $graphFile)) { [void](Build-Graph $false) }
  $g = Get-Content $graphFile -Raw | ConvertFrom-Json
  $words = @($Question.ToLowerInvariant() -split '[^\p{L}\p{N}_]+' | Where-Object { $_.Length -ge 3 } | Select-Object -Unique)
  if (-not $words) { throw 'Question has no usable words.' }
  $adj = @{}
  foreach ($e in $g.edges) {
    foreach ($pair in @(@($e[0], $e[1]), @($e[1], $e[0]))) {
      if (-not $adj.ContainsKey($pair[0])) { $adj[$pair[0]] = New-Object System.Collections.Generic.HashSet[string] }
      [void]$adj[$pair[0]].Add($pair[1])
    }
  }
  $scored = foreach ($nd in $g.nodes) {
    $score = 0; $hits = @()
    $pl = $nd.path.ToLowerInvariant()
    foreach ($w in $words) {
      if ($pl.Contains($w)) { $score += 3 }
      foreach ($s in $nd.symbols) { if ($s.n.ToLowerInvariant().Contains($w)) { $score += 2; $hits += $s } }
    }
    if ($score -gt 0) { [pscustomobject]@{ node = $nd; score = $score; hits = @($hits | Select-Object -First 6) } }
  }
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine("Query: $Question")
  $rank = $scored | Sort-Object score -Descending | Select-Object -First 8
  if (-not $rank) { [void]$sb.AppendLine('No match. Try other words or run: graphify.ps1 build.') }
  foreach ($r in $rank) {
    $p = $r.node.path
    [void]$sb.AppendLine("- $p (score $($r.score))")
    if ($r.hits) { [void]$sb.AppendLine('    at: ' + (($r.hits | ForEach-Object { "$($_.n):L$($_.l)" }) -join ', ')) }
    if ($adj.ContainsKey($p)) { [void]$sb.AppendLine('    linked: ' + (($adj[$p] | Select-Object -First 5) -join ', ')) }
    if ($sb.Length -gt $Budget) { [void]$sb.AppendLine('(truncated at budget)'); break }
  }
  $sb.ToString()
}

function Update-Index {
  $wikiDir = if (Test-Path (Join-Path $root 'wiki' )) { Join-Path $root 'wiki' } else { $root }
  $indexFile = Join-Path $wikiDir 'index.md'
  # Keep hand-written descriptions from the existing index.
  $desc = @{}
  if (Test-Path $indexFile) {
    foreach ($l in [System.IO.File]::ReadAllLines($indexFile)) {
      if ($l -match '^\s*-\s*\[[^\]]*\]\(([^)]+)\):\s*(.+?)\s*$') { $desc[$matches[1]] = $matches[2] }
    }
  }
  $pages = Get-ChildItem -LiteralPath $wikiDir -Recurse -File -Filter *.md |
    Where-Object { $_.FullName -ne $indexFile -and $_.Name -ne 'log.md' } | Sort-Object FullName
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine('# Indice')
  [void]$sb.AppendLine()
  $added = 0
  foreach ($p in $pages) {
    $rel = $p.FullName.Substring($wikiDir.Length + 1).Replace('\', '/')
    $name = [IO.Path]::GetFileNameWithoutExtension($p.Name)
    if ($desc.ContainsKey($rel)) { $d = $desc[$rel] }
    else {
      $added++
      $lines = [System.IO.File]::ReadAllLines($p.FullName)
      $title = ($lines | Where-Object { $_ -match '^#\s+' } | Select-Object -First 1) -replace '^#\s+', ''
      $first = $lines | Where-Object { $_.Trim() -and $_ -notmatch '^(#|---|>|\|)' } | Select-Object -First 1
      if ($first) { $first = $first -replace '^[-*]\s+', '' }
      $d = if ($first) { $first.Trim() } elseif ($title) { $title } else { 'TODO: descrizione.' }
      if ($d.Length -gt 140) { $d = $d.Substring(0, 137) + '...' }
    }
    [void]$sb.AppendLine("- [$name]($rel): $d")
  }
  Set-Content -LiteralPath $indexFile -Value $sb.ToString() -Encoding UTF8
  "OK: index $($pages.Count) pages ($added new) -> $indexFile"
}

switch ($Command) {
  'build'  { Build-Graph $false }
  'update' { Build-Graph $true }
  'query'  { Query-Graph }
  'index'  { Update-Index }
  'sync'   { Update-Index; Build-Graph $true }
}
