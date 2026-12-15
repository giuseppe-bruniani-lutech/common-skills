# Architettura

La repository contiene una cartella per skill sotto `skills/`.
Ogni cartella include `SKILL.md` e tutti i file necessari al suo funzionamento.

- `aircraft-manual` contiene una guida di scrittura senza script.
- `graphify` usa `scripts/graphify.ps1` per indicizzare file e interrogare il grafo locale.
- `skill-guard` usa `scan.ps1` e `rules.json` per analizzare staticamente una cartella.

`graphify` scrive i risultati in `graphify-out/` nella root analizzata.
`skill-guard` scrive i report in `reports/` accanto allo scanner, salvo diversa configurazione.
I risultati generati possono contenere percorsi o estratti locali e non devono essere pubblicati senza verifica.
