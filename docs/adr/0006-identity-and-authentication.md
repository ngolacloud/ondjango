# ADR 0006 — Um `Principal` verificado

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0006 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0006-identity-and-authentication.md)

## Contexto

A guarda de permissões precisa de um chamador verificado. O Seiva valida JWT assinados com RS256 ou ES256 contra um conjunto de chaves injectado.

## Decisão

- Um só `Principal { subject, tenant, permissions }`, que o transporte produz e os casos de uso lêem.
- Sem credencial, o chamador é anónimo e só passa em rotas públicas. Uma credencial inválida é sempre `401`, mesmo numa rota pública.
- Uma rota guardada responde `401` a um anónimo e `403` a quem não tem a permissão.
- JWT entra quando a Ayize souber verificar RS256 e ES256. **Não se escreve criptografia assimétrica em Ayize**, nem se aceita HS256 como substituto.

## Estado da implementação

Construído com tokens estáticos, guardados pelo SHA-256 (`ondjango_http.token_key`), para a procura não comparar o segredo, e entregues ao serviço em `ONDJANGO_TOKENS` ([ADR 0059](0059-development-token.md)). A stdlib da Ayize 0.54.0 tem SHA-2 e HMAC-SHA256, e não tem assinaturas assimétricas.

## Consequências

Serve para desenvolvimento e para chamadas entre serviços com tokens geridos à mão. Não serve ainda para um fornecedor de identidade.
