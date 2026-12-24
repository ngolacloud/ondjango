# ADR 0055 — Esquema das bases de dados do projecto

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0055 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0055-project-schema-independent-of-the-orm.md)

## Contexto

O Seiva tem um ficheiro que descreve as bases de dados do projecto, seja qual for o ORM.

## Decisão

**Adiado.** As migrações são SQL em `migrations/`, e a ligação vem de `DATABASE_URL`. Um serviço separado usa `<MÓDULO>_DATABASE_URL`, o mesmo nome do Seiva. Só haverá um descritor quando houver uma ferramenta que o leia.

## Estado da implementação

`DATABASE_URL` e `migrations/` existem desde o [ADR 0030](0030-pluggable-data-layer.md). O resto não.

## Consequências

Os nomes ficam reservados já, para não divergirem do Seiva.
