# ADR 0034 — Fila de trabalhos durável

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0034 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0034-durable-job-queue.md)

## Contexto

Trabalho demorado não pode correr dentro do pedido nem perder-se se o processo cair.

## Decisão

Uma tabela de trabalhos com `run_at`, tentativas e um prazo de posse. O worker reclama os que estão vencidos, corre-os e marca o resultado na mesma transacção do efeito. Um trabalho com o prazo expirado volta à fila. Cada posse tem um número que veda escritas atrasadas ([ADR 0050](0050-webhook-ledger-claim-fencing.md)).

## Estado da implementação

Nada construído. O relay do outbox já faz a parte de repetir e desistir, em memória.

## Consequências

Depende do [ADR 0030](0030-pluggable-data-layer.md).
