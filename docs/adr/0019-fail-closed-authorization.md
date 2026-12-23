# ADR 0019 — Autorização que nega por omissão

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0019 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0019-fail-closed-authorization.md)

## Contexto

Um método sem permissão declarada não pode tornar-se público por esquecimento.

## Decisão

- Todo o método declara a permissão em `ondjango_contract.method(nome, permissão, …)`. O argumento é obrigatório.
- Uma rota pública declara-se com `ondjango_contract.public()`, que se encontra numa pesquisa.
- Uma permissão vazia faz falhar o `bind`, logo o arranque.

## Estado da implementação

Só o primeiro ponto existe. **Uma permissão vazia (`""`) ainda torna a rota pública sem aviso.** Nenhum dos métodos actuais o faz.

## Consequências

Em Rust isto é um erro de compilação; aqui será um erro no arranque.
