# Architettura

Il repository conserva skill Copilot di progetto in `.github/skills/`.
Ogni skill ha una propria cartella con `SKILL.md` e le eventuali risorse richiamate.

`mykiro` contiene esattamente tre documenti: `SKILL.md`,
`requirements-design.md` e `tasks-implementation.md`.
La skill usa questi documenti per guidare la creazione di specifiche nel progetto
di destinazione. I documenti generati sono distinti dai documenti della skill.

Il flusso passa da requisiti a design, task e implementazione.
Ogni passaggio fino all'implementazione richiede approvazione esplicita.
I task collegano criteri di accettazione, dipendenze ed evidenze delle verifiche.
