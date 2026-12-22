# common-skills

Raccolta di skill riutilizzabili per GitHub Copilot.

## Altre skill

- [aircraft-manual](skills/aircraft-manual/SKILL.md): rende più chiaro il testo tecnico inglese.
- [graphify](skills/graphify/SKILL.md): crea e interroga un indice locale dei file di un progetto.
- [skill-guard](skills/skill-guard/SKILL.md): analizza staticamente una skill prima del suo utilizzo.

Per installarle su Windows, dalla root del clone copia le cartelle desiderate:

```powershell
$dest = Join-Path $env:USERPROFILE '.copilot\skills'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Recurse -Path .\skills\aircraft-manual -Destination $dest
Copy-Item -Recurse -Path .\skills\graphify -Destination $dest
Copy-Item -Recurse -Path .\skills\skill-guard -Destination $dest
```

Se una cartella di destinazione esiste già, esamina le differenze prima di sostituirla.
`graphify` e `skill-guard` richiedono PowerShell 5.1 o successivo. Le altre
piattaforme non sono verificate. Segui le istruzioni nel rispettivo `SKILL.md`.
Un verdetto OK di `skill-guard` non garantisce la sicurezza.
`graphify` crea `graphify-out/` nella cartella analizzata: escludila da Git.

## myKiro

**myKiro** guida un flusso spec-driven: requisiti, design, task, implementazione e verifica.
Richiede l'approvazione esplicita dell'utente dopo requisiti, design e piano dei task.
La skill non riproduce l'interfaccia nativa di Kiro.

La skill è composta da tre documenti in `.github/skills/mykiro/`.
In questo repository Copilot può individuarla come skill di progetto.
Invocala con `/mykiro` seguito dalla richiesta, per esempio:

```text
/mykiro aggiungi un sistema di notifiche
```

La skill crea i documenti della specifica nel progetto di destinazione, sotto
`.kiro/specs/<feature-slug>/`. Non crea automaticamente la fase successiva prima dell'approvazione.

Per renderla disponibile come skill personale, copia la cartella
`.github/skills/mykiro/` in `~/.copilot/skills/mykiro/`.
Questa operazione non viene eseguita automaticamente. Riavvia o aggiorna la sessione
Copilot se necessario e verifica la disponibilità con `/skills list`.
In alternativa, consulta la [documentazione Copilot sulle skill](https://docs.github.com/copilot/how-tos/copilot-cli/customize-copilot/add-skills).

Per l'architettura e le decisioni del repository, consulta [wiki/index.md](wiki/index.md).
