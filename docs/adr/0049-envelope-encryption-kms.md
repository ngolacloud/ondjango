# ADR 0049 — Cifra com chave num guardião

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0049 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0049-envelope-encryption-kms.md)

## Contexto

Segredos guardados com uma chave em variável de ambiente não se conseguem rodar.

## Decisão

Um `contract KeyWrapper` que gera, embrulha e desembrulha chaves de dados, e prende cada segredo ao seu contexto. O primeiro adaptador é o Vault Transit, por HTTP, **a cifrar ele próprio** os segredos pequenos.

## Estado da implementação

Nada construído. A cifra local está bloqueada: a stdlib não tem AES-GCM nem ChaCha20-Poly1305.

## Consequências

Cada leitura de um segredo é um pedido ao Vault, até a Ayize ter cifra autenticada.
