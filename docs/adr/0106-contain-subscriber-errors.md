# ADR 0106 — Conter os erros dos subscritores

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Um subscritor que divide por zero termina a tarefa do relay, e nenhum evento volta a ser entregue. Um `Err` devolvido já é tratado; um erro de execução não.

## Decisão

- Cada entrega corre dentro de `task.guard`, que transforma o erro num `Err`. A partir daí é uma falha como as outras: repete-se e, ao fim de três vezes, vai para as *dead letters*.
- **O que o subscritor escreveu antes de falhar perde-se.** Está na transacção, que só é enviada no fim.
- O motivo guardado tem no máximo 2000 caracteres e nenhum NUL, que o PostgreSQL recusa e que prenderia o relay nesse evento. No log vai só a primeira linha.
- A tarefa dona do estado continua sem correr código dos módulos ([ADR 0101](0101-state-lives-in-one-task.md)): o `task.guard` não desfaz o que já mudou.

## Estado da implementação

Construído em `deliver`, em `pkgs/ondjango_store`. Provado no serviço, com um subscritor que divide por zero na segunda de três encomendas: antes, o relay morria e a terceira nunca era tratada; agora, só a segunda vai para as *dead letters*.

## Consequências

- A Ayize 0.54.0 passa a ser a mínima.
- **Um subscritor que nunca acaba ainda pára a entrega**: não há prazo por entrega. Vê-se em `seiva_worker_passes_total`, que deixa de crescer.
- Não há comando para voltar a entregar uma *dead letter*: é preciso fazê-lo à mão, na base de dados.
- O que o subscritor fizer fora da transacção (um pedido HTTP, por exemplo) não se desfaz, e repete-se em cada tentativa.
