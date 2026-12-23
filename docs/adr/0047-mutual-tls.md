# ADR 0047 — TLS mútuo

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0047 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0047-mutual-tls.md)

## Contexto

Um certificado de cliente é melhor credencial do que um segredo em disco, para máquinas.

## Decisão

O certificado verificado dá um `Principal`, pelo mesmo caminho do token. Não há um segundo modelo de identidade.

## Estado da implementação

Bloqueado: o `http.serve` da Ayize tem HTTPS, com `tls = {cert, key}`, mas não pede certificado ao cliente.

## Consequências

Quem precisa, termina o TLS mútuo num proxy. Aceitar o cabeçalho desse proxy exigirá um ADR próprio.
