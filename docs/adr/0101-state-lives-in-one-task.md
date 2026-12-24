# ADR 0101 — O estado vive numa só tarefa

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

O `http.serve` dá a cada ligação uma tarefa com ambiente próprio, e pelos canais só passam dados. Não há memória partilhada nem trincos.

## Decisão

- Uma tarefa é dona do store e responde a mensagens `(operação, argumento, resposta)`.
- Essa tarefa **não corre código dos módulos**. Um erro ali derrubaria o serviço; um erro num caso de uso dá `500` a um só pedido.
- As tarefas dos pedidos falam com ela por `ondjango_store.remote(inbox)`, que cumpre o mesmo contrato do store.

## Estado da implementação

Construído (`ondjango_store.serve`). Com PostgreSQL, várias tarefas servem a mesma fila, cada uma com a sua ligação ([ADR 0030](0030-pluggable-data-layer.md)). Nos testes usa-se o store directamente, sem tarefa.

## Consequências

Todas as escritas passam por uma fila: é simples e correcto, e é um tecto de desempenho. Uma ida e volta custa cerca de 5 µs. Com o PostgreSQL, a base de dados passa a dona do estado.
