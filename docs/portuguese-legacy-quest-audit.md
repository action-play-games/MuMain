# Portuguese legacy quest-data audit

## Scope

This audit covers the two encrypted Season 6 assets used by the Portuguese
client:

- `src/bin/Data/Local/Por/Quest_por.bmd`
- `src/bin/Data/Local/Por/QuestWords_por.bmd`

It does not treat every ASCII question mark as a typo. A question mark can be
valid punctuation or evidence that an older exporter already replaced an
accented character. Only corrections whose intended Portuguese text is
unambiguous are applied automatically.

## Confirmed corrections

The seven non-empty titles in `Quest_por.bmd` had mixed Windows-1252/UTF-8
encoding. Two titles also filled all 32 bytes and were truncated. They are now
stored as valid UTF-8, with a null terminator, using these values:

| Record | Corrected title |
|---:|---|
| 0 | Pergaminho do Imperador |
| 1 | Os três tesouros de Mu |
| 2 | Obtenha Status de herói! |
| 3 | Segredo da Pedra Negra |
| 4 | Evidência de força |
| 5 | Infiltre no Quartel de Balgass |
| 6 | Entre na área da Escuridão |

The following `QuestWords_por.bmd` records had unambiguous corruption:

| Index | Corrected text |
|---:|---|
| 1 | Boas-vindas ao mundo de Mu.;Estivemos esperando a chegada de um herói como você para pôr fim ao caos que Kundun trouxe ao mundo de Mu. |
| 1500 | Erro no script de diálogo do NPC! |
| 1501 | Selecione uma missão. |
| 1502 | Não existem missões disponíveis. Volte mais tarde. |

Index 1 is Shadow Phantom Soldier's introductory dialogue. Index 1502 is the
text displayed by the same NPC when no quest is available.

## Remaining review

Before these corrections, `QuestWords_por.bmd` contained 2,288 unique records.
Of those, 1,594 records contained at least one literal ASCII `?` (5,572 total).
After the four confirmed replacements, 1,590 records still require a manual
comparison with an authoritative Portuguese Season 6 source. The file also
contains Spanish text in Portuguese slots. These records are intentionally not
machine-translated: doing so would risk changing quest meaning, placeholders
or protocol-sensitive content.

The editable source and validated updater are documented in
`translation-system.md`. Every unlisted quest-word record remains byte-for-byte
identical when the updater runs.
