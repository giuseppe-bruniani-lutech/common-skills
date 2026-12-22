# Decisioni

## Distribuzione autonoma

Le skill in `skills/` includono i propri file di supporto e fanno riferimento
ai file rispetto alla cartella della skill, senza percorsi personali.
Gli script distribuiti sono quelli delle skill selezionate. La documentazione
indica Windows come piattaforma verificata. Lo scanner non garantisce che una
skill sia sicura.

## myKiro

- Il nome visualizzato è `myKiro`. L'identificatore Copilot è `mykiro`,
  in minuscolo come richiesto dal formato delle skill.
- Il percorso `.kiro/specs/<feature-slug>/` raccoglie gli artefatti generati.
  La skill non richiede né dichiara l'integrazione con l'interfaccia Kiro.
- Requisiti, design e piano dei task hanno ciascuno un checkpoint esplicito.
  Una modifica può rendere necessaria una nuova approvazione delle fasi interessate.
- L'installazione personale è separata dal versionamento del repository.

Fonti: [Introducing Kiro](https://kiro.dev/blog/introducing-kiro/),
[Kiro Specs](https://kiro.dev/docs/specs/) e
[Copilot CLI agent skills](https://docs.github.com/copilot/how-tos/copilot-cli/customize-copilot/add-skills).
