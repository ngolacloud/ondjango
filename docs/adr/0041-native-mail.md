# ADR 0041 — Correio electrónico

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0041 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0041-native-mail.md)

## Contexto

Quase todos os serviços enviam correio, e enviá-lo dentro do pedido torna-o lento e frágil.

## Decisão

Um `contract Mailer` com `send(mensagem)`. A mensagem recusa mudanças de linha nos cabeçalhos. O envio passa pela fila ([ADR 0034](0034-durable-job-queue.md)). O primeiro adaptador fala a **API HTTP** de um fornecedor.

## Estado da implementação

Nada construído. SMTP está bloqueado: `net.dial` abre TCP sem TLS e não há STARTTLS, e enviar credenciais em claro não é opção.

## Consequências

Difere do Seiva, onde o SMTP é o primeiro adaptador.
