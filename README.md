# common-skills

Raccolta di skill riutilizzabili per GitHub Copilot.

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
