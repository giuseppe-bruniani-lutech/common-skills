---
name: graphify
description: "Recupero contesto a basso costo di token: costruisce e interroga un knowledge graph locale (file, simboli, link) di un progetto o della wiki. Usala SEMPRE prima di leggere file per capire un progetto o recuperare conoscenza. Si invoca con /graphify <domanda>."
---

# /graphify

Scopo: trovare i file giusti senza leggere tutto. Script PowerShell, nessuna dipendenza (no Python/Node).

Script: `scripts\graphify.ps1`, relativo alla cartella che contiene questo `SKILL.md`.

## Procedura

1. Root = progetto di lavoro, oppure la cartella della wiki per conoscenza trasversale.
2. Se `<root>\graphify-out\GRAPH_REPORT.md` manca: `build`. Se esiste ma i file sono cambiati: `update` (rilegge solo i file modificati).
3. Leggi `GRAPH_REPORT.md` (breve: hub e aree).
4. Per ogni domanda: `query`. Output = file, simboli con numero di riga, file collegati.
5. Leggi SOLO i file e gli intervalli di riga indicati (`view` con `view_range`). Mai l'intero repo.
6. Se `query` non trova nulla: cambia parole chiave, poi usa `grep`.

## Comandi

```powershell
$g = "$env:USERPROFILE\.copilot\skills\graphify\scripts\graphify.ps1"
& $g build  -Path .
& $g update -Path .
& $g index  -Path .   # rigenera wiki/index.md dalle pagine
& $g sync   -Path .   # index + update, a fine task
& $g query  -Path . -Question "parole chiave" -Budget 3000
```

Questi comandi assumono l'installazione in `$env:USERPROFILE\.copilot\skills\graphify`.
Se la skill si trova altrove, imposta `$g` sul percorso del suo script.
Sostituisci `.` con la root del progetto, se diversa dalla cartella corrente.

## Regole

- `graphify-out/` e' generato: non committarlo (aggiungilo a `.gitignore`), non modificarlo a mano.
- Il grafo e' un indice, non la verita': per i dettagli leggi il file sorgente.
- Dopo modifiche importanti ai file, esegui `update`.
- Il grafo non sostituisce `wiki/index.md`: leggi comunque l'indice della wiki del progetto.
- Limiti: legami da import/link per nome file (euristica); simboli da regex; niente analisi semantica.
