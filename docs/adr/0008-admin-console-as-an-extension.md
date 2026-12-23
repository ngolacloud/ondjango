# ADR 0008 — A consola de administração é uma extensão

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0008 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0008-admin-console-as-an-extension.md)

## Contexto

Uma consola servida por omissão em `/admin` é superfície de ataque em serviços que não a pediram.

## Decisão

A consola, se existir, é um pacote à parte, `ondjango_console`, que a raiz monta explicitamente. `ondjango_http` não serve `/admin`. A página leva uma política CSP com o hash do que serve, sem `unsafe-inline`.

## Estado da implementação

Nada construído. `/admin` responde `404`.

## Consequências

A base fica só com saúde, contrato e módulos.
