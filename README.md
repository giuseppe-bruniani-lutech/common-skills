# Common skills

Questa repository raccoglie skill riutilizzabili per agenti.
Ogni cartella in `skills/` contiene un file `SKILL.md` e i relativi file di supporto.

## Skill

- [aircraft-manual](skills/aircraft-manual/SKILL.md): rende più chiaro il testo tecnico inglese.
- [graphify](skills/graphify/SKILL.md): crea e interroga un indice locale dei file di un progetto.
- [skill-guard](skills/skill-guard/SKILL.md): analizza staticamente una skill prima del suo utilizzo.

## Installazione su Windows

Serve PowerShell 5.1 o successivo per `graphify` e `skill-guard`.
Clona la repository, poi copia le cartelle delle skill desiderate nella directory utente di Copilot:

```powershell
$dest = Join-Path $env:USERPROFILE '.copilot\skills'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Recurse -Path .\skills\aircraft-manual -Destination $dest
Copy-Item -Recurse -Path .\skills\graphify -Destination $dest
Copy-Item -Recurse -Path .\skills\skill-guard -Destination $dest
```

Esegui i comandi dalla root del clone. Se una cartella di destinazione esiste già, esamina le differenze prima di sostituirla.
Segui le istruzioni nel rispettivo `SKILL.md`. Le altre piattaforme non sono verificate.

`skill-guard` segnala solo i rischi rilevati dalle sue regole statiche: un verdetto OK non garantisce la sicurezza.
`graphify` crea `graphify-out/` nella cartella analizzata. Escludi questa cartella da Git nel progetto analizzato.

La [wiki](wiki/index.md) descrive struttura e decisioni della repository.
