# ADR 0015 — Limitador de taxa partilhado

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0015 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0015-distributed-rate-limit.md)

## Contexto

Com N réplicas, um limitador por processo deixa passar N vezes o limite.

## Decisão

Primeiro constrói-se o limitador por processo, na tarefa dona do estado ([ADR 0101](0101-state-lives-in-one-task.md)). Depois, um `contract RateLimitStore` com `check(key, limit, window)`, que tem de contar e expirar num só passo. Se o store partilhado falhar, o pedido passa.

## Estado da implementação

Nada construído, nem o limitador por processo.

## Consequências

A Ayize não traz cliente Redis. O PostgreSQL do [ADR 0030](0030-pluggable-data-layer.md) é o candidato a store partilhado.
