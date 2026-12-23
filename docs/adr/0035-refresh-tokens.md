# ADR 0035 — Tokens de renovação

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0035 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0035-refresh-tokens.md)

## Contexto

Sessões longas precisam de um token que se renove, se revogue e denuncie um roubo.

## Decisão

Token opaco de 256 bits aleatórios, guardado só pelo SHA-256. Cada uso troca-o por outro da mesma família. Usar um já trocado revoga a família inteira.

## Estado da implementação

Nada construído. A stdlib tem o necessário para esta parte (`crypto.token_hex`, `hash.sha256_hex`).

## Consequências

O token de acesso emparelhado é um JWT, que está bloqueado ([ADR 0038](0038-oauth-authz-server.md)). Pode começar com um token de acesso opaco.
