# ADR 0026 — Controlo de carga por rota

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0026 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0026-per-route-load-control.md)

## Contexto

Uma rota lenta não pode consumir o serviço inteiro. O mesmo vale para um subscritor: há um só relay, e um que nunca acabe pára todos os eventos.

## Decisão

- `limit(prefixo, segundos, máximo)` dá às rotas de um prefixo um tempo máximo (`504`), um número máximo de pedidos em curso (`503` com `Retry-After: 1`), ou os dois. Escolhe-os quem compõe a aplicação, com `app.controlled([…])`.
- Vale o prefixo mais longo, sozinho, por segmentos inteiros do modelo da rota. As rotas de um prefixo partilham o mesmo máximo.
- **Nunca se põe em fila**: o que passa do máximo é recusado logo.
- Aplica-se depois da autenticação, da permissão e da validação do corpo. Quem não pode entrar não ocupa lugar.
- Um limite numa rota que não existe, repetido ou vazio impede o arranque.
- **Cada entrega de um evento tem 30 s**, ou os de `subscriber(…).within(segundos)`. Passado o prazo, é uma falha como as outras ([ADR 0106](0106-contain-subscriber-errors.md)). O prazo cobre só o código do subscritor, nunca o `commit`, e o tempo em que a base de dados não respondeu não conta como falha.

## Estado da implementação

Construído em `pkgs/ondjango_http`, `pkgs/ondjango_edge` (os lugares ocupados) e `pkgs/ondjango_store` (as entregas), sobre o `task.scope` da Ayize 0.54.0, que pára até um ciclo sem fim. O `shop_api` dá 30 s a todas as rotas e não põe máximo em nenhuma.

Provado no serviço, com uma rota de 1 s limitada a 0,4 s e 2 lugares: de 10 pedidos ao mesmo tempo, 8 receberam `503` em menos de 10 ms e 2 receberam `504` aos 0,4 s. As outras rotas responderam em 7 ms.

## Consequências

- O prazo não tem custo mensurável. O máximo custa cerca de 9 % numa leitura em memória, porque pede o lugar à tarefa que os conta ([ADR 0101](0101-state-lives-in-one-task.md)); só o pagam as rotas que o têm.
- **Um `504` não garante que nada foi feito**: o prazo pode acabar entre o `commit` e a resposta. Com `Idempotency-Key`, repetir é seguro.
- O prazo não interrompe uma leitura de rede ou de ficheiro a meio: a resposta sai quando ela acabar, e até lá o lugar está ocupado.
- O máximo é de cada réplica.
- No Seiva, o limite geral de 30 s responde `408`; aqui, um pedido que o passe recebe `504`.
