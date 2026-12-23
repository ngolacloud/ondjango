# ADR 0044 — RLS do PostgreSQL

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0044 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0044-native-rls.md)

## Contexto

Um filtro de inquilino esquecido numa consulta mostra dados de outros.

## Decisão

Segunda linha de defesa no adaptador PostgreSQL: cada transacção define o inquilino com `SET LOCAL` e as tabelas têm RLS forçado. Sem inquilino definido, não se vê nada. O trabalho entre inquilinos usa um caminho próprio, registado na auditoria.

## Estado da implementação

Nada construído. O [ADR 0030](0030-pluggable-data-layer.md) já existe, mas guarda o inquilino dentro do nome da tabela: o RLS precisa dele numa coluna própria.

## Consequências

Não substitui o [ADR 0005](0005-object-level-authorization-bola.md): complementa-o.
