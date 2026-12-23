# ADR 0040 — Login OIDC

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0040 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0040-oidc-sso-flow.md)

## Contexto

O login num fornecedor externo exige descobrir as chaves, rodá-las e validar o `id_token`.

## Decisão

O desenho é o do Seiva: emissores permitidos por lista, chaves guardadas por `kid`, um só pedido quando aparece um `kid` novo, e recusa se não se conseguir confirmar.

## Estado da implementação

Bloqueado na verificação RS256/ES256, como o [ADR 0006](0006-identity-and-authentication.md). A descoberta e a renovação das chaves já se podiam escrever com `http.get`.

## Consequências

Entretanto, um proxy que faça o login e entregue um token do Ondjango resolve o caso.
