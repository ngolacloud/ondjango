# ADR 0019 — Autorização que nega por omissão

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0019 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0019-fail-closed-authorization.md)

## Contexto

Um método sem permissão declarada não pode tornar-se público por esquecimento.

## Decisão

- Todo o método declara a permissão em `ondjango_contract.method(nome, permissão, …)`. O argumento é obrigatório.
- Uma rota pública declara-se com `ondjango_contract.public()`, que se encontra numa pesquisa.
- Uma permissão vazia faz falhar o `bind`, logo o arranque.

## Estado da implementação

Construído e testado em `pkgs/ondjango_contract`. O serviço recusa arrancar e diz qual é o método e como o resolver. A guarda também recusa uma permissão vazia, se alguma lá chegar sem passar pelo `bind`. Uma rota pública não pede credencial no OpenAPI. Nenhum método actual é público.

## Consequências

- Em Rust isto é um erro de compilação; aqui é um erro no arranque.
- `grep -rn 'public()'` dá a lista das rotas abertas.
- Numa rota pública, uma credencial inválida continua a dar `401`: só a ausência dela é aceite.
