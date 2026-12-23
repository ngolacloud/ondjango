# ADR 0028 — Vários workers sem efeitos repetidos

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0028 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0028-worker-concurrency-safety.md)

## Contexto

Ao correr N réplicas, duas não podem aplicar o mesmo evento.

## Decisão

- O efeito e a marca no inbox entram na mesma transacção. É esta a garantia que conta.
- Com uma base de dados, cada relay reserva os eventos que tira durante 30 segundos, e os outros saltam-nos. O Seiva usa um trinco na linha do cursor; aqui não há cursor, porque um evento entregue sai do outbox.
- A reserva só evita trabalho repetido. Se acabar antes da entrega, o inbox impede o segundo efeito.

## Estado da implementação

Construído com o [ADR 0030](0030-pluggable-data-layer.md) e testado com dois serviços, um deles morto a meio.

## Consequências

- Com PostgreSQL podem correr várias réplicas. Em memória, só uma.
- Se uma réplica morrer, os eventos que tinha tirado esperam até 30 segundos.
- Com várias réplicas, **a ordem entre eventos não é garantida**.
