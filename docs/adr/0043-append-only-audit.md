# ADR 0043 — Auditoria encadeada

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0043 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0043-append-only-audit.md)

## Contexto

Um registo que se pode editar sem deixar rasto não serve de prova.

## Decisão

Cada entrada guarda o hash da anterior. É a base de dados que calcula a cadeia, e o papel do serviço só pode inserir. Para acções críticas, a falha ao registar impede a operação.

## Estado da implementação

Nada construído. Depende dos [ADR 0013](0013-admin-mutation-audit.md) e [0030](0030-pluggable-data-layer.md).

## Consequências

A verificação percorre a cadeia e diz onde se partiu.
