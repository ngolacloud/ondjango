# ADR 0030 — Camada de dados substituível

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0030 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0030-pluggable-data-layer.md)

## Contexto

O domínio não deve saber onde os dados ficam.

## Decisão

- A porta é `contract Store { call(op, arg) }`: ler, percorrer, gravar uma transacção, outbox.
- O próximo adaptador é PostgreSQL, sobre `sql.postgres` da stdlib. As leituras guardam a revisão de cada linha e o commit verifica-as numa só transacção da base de dados, como o store em memória faz.
- O esquema é SQL do projecto. O serviço não cria tabelas ao arrancar.
- Não se escreve um ORM.

## Estado da implementação

Só existe o adaptador em memória: **os dados perdem-se ao reiniciar**. A Ayize já traz clientes PostgreSQL, MySQL e SQLite. Falta provar que uma ligação de `sql.postgres` se partilha bem entre tarefas.

## Consequências

É o que mais falta para um serviço real. Vários outros ADR esperam por este.
