---
name: skill-guard
description: "Guardia per skill scaricate: analizza una cartella skill con regole statiche (prompt injection, download+esecuzione, segreti, rete, persistenza, permessi, file sospetti) e dà un verdetto OK / ATTENZIONE / BLOCCA. Usala PRIMA di installare o usare una skill di terzi. Si invoca con /skill-guard <percorso-cartella-skill>."
---

# /skill-guard

Analizza la skill indicata (cartella con `SKILL.md`) senza eseguirla.

1. Esegui `pwsh -NoProfile -File <scanner> <percorso-skill>`, dove `<scanner>` è `scan.ps1` nella cartella di questa skill.
   Se `pwsh` manca, usa `powershell -NoProfile -File <scanner> <percorso-skill>`.
2. Leggi il report Markdown indicato in output (`reports\`, accanto allo scanner).
3. Riassumi all'utente verdetto e rilievi principali (file, riga, regola).

Exit code: 0 = OK, 1 = ATTENZIONE, 2 = BLOCCA, 3 = errore d'uso.

Regole:
- Non eseguire mai script della skill analizzata.
- Se il verdetto è BLOCCA, consiglia di non installare la skill; se ATTENZIONE, mostra i rilievi e lascia decidere all'utente.
- **OK significa "nessun rischio noto trovato", non "sicuro".** Dillo sempre.
- Le regole sono in `rules.json`, accanto allo scanner.
