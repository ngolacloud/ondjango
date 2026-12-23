# ADR 0016 — Consola em dxjs

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0016 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0016-dxjs-admin-console.md)

## Contexto

O Seiva oferece a consola dxjs como alternativa à página embutida.

## Decisão

A mesma consola dxjs serve o Ondjango, porque lê só o `openapi.json` e o registo do [ADR 0009](0009-per-module-admin-registration.md), que são iguais. Não se escreve uma segunda.

## Estado da implementação

Nada construído. Depende dos [ADR 0008](0008-admin-console-as-an-extension.md) e [0009](0009-per-module-admin-registration.md).

## Consequências

É mais uma razão para manter o contrato igual ao do Seiva ([ADR 0100](0100-own-name-same-wire-contract.md)).
