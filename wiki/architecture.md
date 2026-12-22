# Architettura

Il repository conserva skill Copilot di progetto in `.github/skills/` e
skill da installare separatamente in `skills/`.
Ogni skill ha una propria cartella con `SKILL.md` e le eventuali risorse richiamate.

- `aircraft-manual` contiene una guida di scrittura senza script.
- `graphify` usa `scripts/graphify.ps1` per indicizzare file e interrogare il grafo locale.
- `skill-guard` usa `scan.ps1` e `rules.json` per analizzare staticamente una cartella.

`graphify` scrive i risultati in `graphify-out/` nella root analizzata.
`skill-guard` scrive i report in `reports/` accanto allo scanner, salvo diversa configurazione.
I risultati generati possono contenere percorsi o estratti locali e non devono essere pubblicati senza verifica.

`mykiro` contiene esattamente tre documenti: `SKILL.md`,
`requirements-design.md` e `tasks-implementation.md`.
La skill usa questi documenti per guidare la creazione di specifiche nel progetto
di destinazione. I documenti generati sono distinti dai documenti della skill.

Il flusso passa da requisiti a design, task e implementazione.
Ogni passaggio fino all'implementazione richiede approvazione esplicita.
I task collegano criteri di accettazione, dipendenze ed evidenze delle verifiche.
