# ADR 0001 — Fundações do Ondjango

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0001 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0001-seiva-foundations.md)

## Contexto

O Seiva fixou três coisas à partida: repositório próprio, contrato que nasce no código e NATS JetStream como barramento por omissão. O Ondjango é outro produto, noutra linguagem, e tem de decidir as mesmas três.

## Decisão

1. **Repositório próprio**, `ngolacloud/ondjango`. Não depende do Seiva em Rust; usa-o só como oráculo nos testes ([ADR 0103](0103-seiva-is-the-oracle.md)).
2. **O contrato nasce em Ayize.** O descritor da facade é a única fonte: dele saem as rotas, a guarda de permissões, a validação e o OpenAPI.
3. **Nenhum broker por omissão.** O relay corre no mesmo processo. Um broker entra quando houver um serviço separado que precise dele, atrás do mesmo contrato de subscritor ([ADR 0021](0021-in-process-event-bus-and-choreography.md)).

## Estado da implementação

Os pontos 1 e 2 estão construídos (`pkgs/ondjango_contract`). Não há gRPC nem broker. A stdlib da Ayize não traz cliente NATS, AMQP nem Kafka.

## Consequências

Um serviço Ondjango arranca com um só binário e nada à volta. Em troca, hoje só há monólito.
