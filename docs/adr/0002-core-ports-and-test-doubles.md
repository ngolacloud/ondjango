# ADR 0002 — Portas do núcleo e duplos em memória

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0002 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0002-core-ports-and-test-doubles.md)

## Contexto

Um caso de uso tem de se escrever e testar sem servidor nem base de dados. No Seiva isso são traits em `seiva-ports` com duplos em `seiva-testing`.

## Decisão

- As portas são `contract` da Ayize, que são estruturais. Cada módulo declara só os métodos que usa, na sua camada `application`, e não importa um pacote de portas.
- A transacção é por âmbito: `uow.transaction(scope, fn(tx) => …)`. Não há `begin`/`commit` nas mãos do módulo.
- O store em memória é o duplo de teste **e** um dos dois adaptadores. Não há uma segunda implementação só para testes.
- Um erro de porta é um `Err(texto)`; a facade dá-lhe o tipo que decide o código HTTP.

## Estado da implementação

Construído: `contract Store` em `pkgs/ondjango_store`, `contract UnitOfWork` em cada `application`, repositórios em cada `domain`. **Falta o relógio:** `orders_interface` e o store chamam `time.unix_secs` e `time.unix_millis` directamente, por isso a expiração da idempotência não se consegue testar.

## Consequências

Nenhum módulo depende da framework para declarar o que precisa. O custo é a mesma `contract UnitOfWork` repetida em cada módulo.
