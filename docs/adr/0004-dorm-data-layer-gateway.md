# ADR 0004 — O gateway do DORM

- Estado: Não se aplica
- Data: 2026-12-23
- Origem: [ADR 0004 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0004-dorm-data-layer-gateway.md)

## Contexto

O Seiva isolou o DORM num só crate, para o resto do código não conhecer o ORM.

## Decisão

O DORM é uma biblioteca Rust e não se usa a partir da Ayize. **Fica a regra que o motivou:** cada adaptador de dados vive num só pacote, e só a raiz de composição o nomeia ([ADR 0030](0030-pluggable-data-layer.md)).

## Estado da implementação

Só existe o adaptador em memória, dentro de `ondjango_store`.

## Consequências

Nenhuma decisão do Ondjango depende do DORM.
