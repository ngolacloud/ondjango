# ADR 0028 — Vários workers sem efeitos repetidos

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0028 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0028-worker-concurrency-safety.md)

## Contexto

Ao correr N réplicas, duas não podem aplicar o mesmo evento.

## Decisão

- O efeito e a marca no inbox entram na mesma transacção. É esta a garantia que conta.
- Com uma base de dados, cada consumidor corre uma passagem de cada vez, com um trinco na linha do seu cursor, como o Seiva passou a fazer.
- Até lá, o relay corre numa só tarefa de um só processo.

## Estado da implementação

O primeiro ponto está construído e testado. O segundo depende do [ADR 0030](0030-pluggable-data-layer.md).

## Consequências

Hoje não se pode correr mais do que uma réplica, porque o estado está na memória do processo.
