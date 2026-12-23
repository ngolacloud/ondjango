# ADR 0039 — Provisionamento SCIM

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0039 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0039-scim-provisioning.md)

## Contexto

Clientes empresariais criam e desactivam contas a partir do seu directório.

## Decisão

`/Users` e `/Groups` com `PATCH`, filtros só sobre atributos permitidos, página limitada, e repetição sem efeito por `externalId`. Apagar desactiva.

## Estado da implementação

Nada construído, e nada o bloqueia na linguagem.

## Consequências

As rotas do SCIM não seguem a regra de nomes das facades. Será um pacote que monta as suas próprias rotas ([ADR 0010](0010-extension-integration-contract.md)).
