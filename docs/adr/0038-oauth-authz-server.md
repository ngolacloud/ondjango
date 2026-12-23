# ADR 0038 — Servidor OAuth 2.1

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0038 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0038-oauth-authz-server.md)

## Contexto

Uma plataforma auto-hospedada pode ter de emitir os seus próprios tokens.

## Decisão

O desenho é o do Seiva: código de uso único com PKCE, `redirect_uri` por comparação exacta, clientes confidenciais e públicos, chaves publicadas em JWKS.

## Estado da implementação

Bloqueado na assinatura dos tokens (RS256 ou ES256). O registo de clientes e o PKCE podiam fazer-se já, mas sem token não servem para nada.

## Consequências

O Ondjango consome tokens, não os emite.
