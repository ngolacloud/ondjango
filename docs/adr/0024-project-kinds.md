# ADR 0024 — Tipos de projecto

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0024 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0024-project-kinds.md)

## Contexto

Nem todo o serviço é uma API: há workers, gateways e processadores de eventos.

## Decisão

Os quatro tipos do Seiva (`api`, `worker`, `gateway`, `event`) servem de modelos em `examples/`, para copiar. Só haverá um gerador quando houver utilizadores para ele.

## Estado da implementação

Só existe um projecto do tipo `api`, o `apps/shop_api`.

## Consequências

A Ayize já tem `ayize new`; uma CLI do Ondjango teria de valer mais do que isso.
