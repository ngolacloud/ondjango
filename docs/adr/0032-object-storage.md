# ADR 0032 — Armazenamento de objectos

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0032 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0032-object-storage.md)

## Contexto

Ficheiros grandes não pertencem à base de dados.

## Decisão

Um `contract ObjectStore` com `put`, `get`, `head`, `delete`, `list` e URL assinado. A chave leva sempre o inquilino à frente, e sem inquilino é erro. Dois adaptadores: disco, que recusa sair da sua pasta, e S3, assinado com o HMAC-SHA256 da stdlib.

## Estado da implementação

Nada construído.

## Consequências

O corpo dos pedidos chega inteiro à memória, por isso os ficheiros grandes vão directamente ao S3 com URL assinado.
