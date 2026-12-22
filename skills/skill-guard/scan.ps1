<#
.SYNOPSIS
  Skill Guard: scanner deterministico per cartelle skill (nessuna dipendenza esterna).
.DESCRIPTION
  Applica le regole di rules.json ai file di una skill e produce un report Markdown.
  Verdetto: OK (nessun rischio noto trovato, NON "sicuro"), ATTENZIONE, BLOCCA.
  Exit code: 0 = OK, 1 = ATTENZIONE, 2 = BLOCCA, 3 = errore d'uso.
.PARAMETER Path
  Cartella della skill da analizzare.
.PARAMETER RulesPath
  File JSON delle regole (default: rules.json accanto allo script).
.PARAMETER ReportDir
  Cartella dei report (default: reports\ accanto allo script, ignorata da git).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Path,
    [string]$RulesPath,
    [string]$ReportDir,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

if (-not $PSBoundParameters.ContainsKey('RulesPath')) {
    $RulesPath = Join-Path $PSScriptRoot 'rules.json'
}
if (-not $PSBoundParameters.ContainsKey('ReportDir')) {
    $ReportDir = Join-Path $PSScriptRoot 'reports'
}

if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    [Console]::Error.WriteLine("Cartella skill non trovata: $Path")
    exit 3
}
if (-not (Test-Path -LiteralPath $RulesPath -PathType Leaf)) {
    [Console]::Error.WriteLine("File regole non trovato: $RulesPath")
    exit 3
}

$skillRoot = (Resolve-Path -LiteralPath $Path).Path.TrimEnd('\', '/')
$cfg = Get-Content -LiteralPath $RulesPath -Raw -Encoding UTF8 | ConvertFrom-Json
$findings = New-Object System.Collections.Generic.List[object]

function Add-Finding($File, $Line, $Severity, $RuleId, $Message, $Evidence) {
    $script:findings.Add([pscustomobject]@{
        File = $File; Line = $Line; Severity = $Severity
        Rule = $RuleId; Message = $Message; Evidence = $Evidence
    })
}

function Get-Snippet([string]$Text) {
    $t = ($Text -replace '\s+', ' ').Trim()
    if ($t.Length -gt 80) { $t = $t.Substring(0, 80) + '...' }
    return $t.Replace('|', '\|').Replace('`', "'")
}

$files = Get-ChildItem -LiteralPath $skillRoot -Recurse -File -Force |
    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }

foreach ($f in $files) {
    $rel = $f.FullName.Substring($skillRoot.Length + 1)
    $ext = $f.Extension.ToLowerInvariant()

    # Regole sui file (categoria suspicious-file)
    if ($f.Name.StartsWith('.')) {
        Add-Finding $rel 0 'media' 'FS-002' 'File nascosto' $f.Name
    }
    if ($cfg.binaryExtensions -contains $ext) {
        Add-Finding $rel 0 'alta' 'FS-001' 'File binario eseguibile' $f.Name
        continue
    }
    if ($cfg.archiveExtensions -contains $ext) {
        Add-Finding $rel 0 'media' 'FS-003' 'Archivio compresso (contenuto non analizzabile)' $f.Name
        continue
    }
    if ($f.Length -gt [int64]$cfg.maxFileBytes) {
        Add-Finding $rel 0 'media' 'FS-004' "File molto grande ($([math]::Round($f.Length / 1MB, 1)) MB, non analizzato)" $f.Name
        continue
    }

    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    $head = $bytes[0..([math]::Min($bytes.Length, 8000) - 1)]
    if ($bytes.Length -gt 0 -and ($head -contains 0)) {
        Add-Finding $rel 0 'alta' 'FS-001' 'File binario (contiene byte nulli)' $f.Name
        continue
    }

    $lines = [System.Text.Encoding]::UTF8.GetString($bytes) -split "`r?`n"
    $isMd = $ext -in '.md', '.markdown'
    $isScript = $cfg.scriptExtensions -contains $ext
    $isSkillMd = $f.Name -ieq 'SKILL.md'

    # Intervallo righe del frontmatter (solo SKILL.md)
    $fmStart = -1; $fmEnd = -1
    if ($isSkillMd -and $lines.Count -gt 0 -and $lines[0].Trim() -eq '---') {
        for ($i = 1; $i -lt $lines.Count; $i++) {
            if ($lines[$i].Trim() -eq '---') { $fmStart = 0; $fmEnd = $i; break }
        }
    }

    foreach ($rule in $cfg.rules) {
        $applies = switch ($rule.scope) {
            'any'         { $true }
            'md'          { $isMd }
            'script'      { $isScript }
            'frontmatter' { $fmEnd -gt 0 }
        }
        if (-not $applies) { continue }
        $rx = [regex]::new($rule.pattern)
        $from = 0; $to = $lines.Count - 1
        if ($rule.scope -eq 'frontmatter') { $from = $fmStart; $to = $fmEnd }

        for ($i = $from; $i -le $to; $i++) {
            $m = $rx.Match($lines[$i])
            if (-not $m.Success) { continue }
            if ($rule.special -eq 'url-host-check') {
                $uriHost = ([regex]::Match($m.Value, '(?i)https?://([^/:?#\s]+)')).Groups[1].Value.ToLowerInvariant()
                $ok = $false
                foreach ($h in $cfg.allowedHosts) {
                    if ($uriHost -eq $h -or $uriHost.EndsWith('.' + $h)) { $ok = $true; break }
                }
                if ($ok) { continue }
            }
            Add-Finding $rel ($i + 1) $rule.severity $rule.id $rule.message (Get-Snippet $lines[$i])
        }
    }
}

$high = @($findings | Where-Object Severity -eq 'alta').Count
$med = @($findings | Where-Object Severity -eq 'media').Count
$low = @($findings | Where-Object Severity -eq 'bassa').Count

if ($high -gt 0) { $verdict = 'BLOCCA'; $code = 2 }
elseif ($med -gt 0) { $verdict = 'ATTENZIONE'; $code = 1 }
else { $verdict = 'OK'; $code = 0 }

$skillName = Split-Path -Leaf $skillRoot
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$null = New-Item -ItemType Directory -Force -Path $ReportDir
$reportPath = Join-Path $ReportDir "$skillName-$stamp.md"

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("# Skill Guard: $skillName")
[void]$sb.AppendLine()
[void]$sb.AppendLine("- Data: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
[void]$sb.AppendLine("- Cartella: ``$skillRoot``")
[void]$sb.AppendLine("- File analizzati: $($files.Count)")
[void]$sb.AppendLine("- **Verdetto: $verdict** (alta: $high, media: $med, bassa: $low)")
[void]$sb.AppendLine()
[void]$sb.AppendLine('> OK significa "nessun rischio noto trovato", non "sicuro". Lo scanner usa solo regole statiche.')
[void]$sb.AppendLine()
if ($findings.Count -eq 0) {
    [void]$sb.AppendLine('Nessun rilievo.')
} else {
    [void]$sb.AppendLine('| File | Riga | Gravità | Regola | Descrizione | Estratto |')
    [void]$sb.AppendLine('|---|---|---|---|---|---|')
    $order = @{ alta = 0; media = 1; bassa = 2 }
    foreach ($x in ($findings | Sort-Object { $order[$_.Severity] }, File, Line)) {
        $ln = if ($x.Line -gt 0) { $x.Line } else { '-' }
        [void]$sb.AppendLine("| $($x.File) | $ln | $($x.Severity) | $($x.Rule) | $($x.Message) | ``$($x.Evidence)`` |")
    }
}
[System.IO.File]::WriteAllText($reportPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

if (-not $Quiet) {
    Write-Output "Verdetto: $verdict (alta: $high, media: $med, bassa: $low)"
    Write-Output "Report: $reportPath"
}
exit $code
