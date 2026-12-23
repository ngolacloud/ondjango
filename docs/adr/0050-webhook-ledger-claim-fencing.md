# ADR 0050 — Vedar escritas atrasadas

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0050 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0050-webhook-ledger-claim-fencing.md)

## Contexto

Um worker lento pode gravar o resultado de um trabalho que outro já retomou.

## Decisão

Cada posse incrementa um número na linha. O resultado só se grava se esse número ainda for o mesmo, e a recusa conta-se à parte.

## Estado da implementação

Nada construído. A regra já se aplica noutra forma: o commit do store recusa quem leu uma revisão antiga ([ADR 0102](0102-optimistic-transactions.md)).

## Consequências

Entra com os [ADR 0033](0033-webhook-delivery-engine.md) e [0034](0034-durable-job-queue.md) desde o primeiro dia, e não como correcção.
