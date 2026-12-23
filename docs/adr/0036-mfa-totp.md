# ADR 0036 — Segundo factor TOTP

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0036 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0036-mfa-totp.md)

## Contexto

Uma palavra-passe roubada não deve chegar para entrar.

## Decisão

O desenho é o do Seiva: segredo cifrado, janela de um passo para cada lado, cada código aceite uma só vez, e códigos de recuperação de uso único.

## Estado da implementação

Bloqueado por duas faltas na stdlib: cifra autenticada, para guardar o segredo, e HMAC-SHA1, que é o que as aplicações de autenticação usam por omissão. Só há HMAC-SHA256.

## Consequências

O segundo factor fica no fornecedor de identidade.
