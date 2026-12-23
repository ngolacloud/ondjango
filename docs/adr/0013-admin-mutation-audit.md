# ADR 0013 — Auditoria das mutações

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0013 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0013-admin-mutation-audit.md)

## Contexto

É preciso saber quem mudou o quê, sem guardar segredos.

## Decisão

Um `contract AuditSink` recebe, por cada pedido que muda estado, o actor, o inquilino, a operação, o resultado e o `request_id`. **Nunca o corpo.** As recusas também se registam. Uma falha ao registar escreve-se no log e não faz falhar o pedido.

## Estado da implementação

Nada construído. O `Principal` e o `request_id` já estão disponíveis em `ondjango_http.handle`, que é onde isto entra.

## Consequências

O modo mais exigente, em que a falha impede a operação, é o do [ADR 0043](0043-append-only-audit.md).
