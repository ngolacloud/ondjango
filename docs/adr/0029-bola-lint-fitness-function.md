# ADR 0029 — Lint do âmbito global

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0029 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0029-bola-lint-fitness-function.md)

## Contexto

Um âmbito global escrito num caso de uso contorna o isolamento entre inquilinos.

## Decisão

O `lint.az` recusa `global_scope(` em `domain`, `facade` e `application`. Na raiz e em `interface`, exige o comentário `ondjango:allow-global — razão` na mesma linha ou na anterior.

## Estado da implementação

Nada construído. Hoje os usos estão todos na raiz (`shop.az`, para o `inventory`) e no relay do store. Nenhum está marcado.

## Consequências

O store já respeita o âmbito ([ADR 0005](0005-object-level-authorization-bola.md)), por isso o âmbito global é o que resta para contornar o isolamento.
