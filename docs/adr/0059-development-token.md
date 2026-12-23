# ADR 0059 — Token de desenvolvimento

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0059 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0059-development-token.md)

## Contexto

Um projecto novo responde `401` a tudo, e a saída fácil é tirar a guarda.

## Decisão

O token de desenvolvimento é gerado para cada cópia do código, guardado fora do git com acesso só do dono, e entregue ao serviço por variável de ambiente. O código do serviço não sabe que existe um modo de desenvolvimento.

## Estado da implementação

Nada construído, e hoje é pior: `shop-token` está escrito em `apps/shop_api/src/shop.az`. É o mesmo valor do exemplo em Rust, de que a paridade precisa.

## Consequências

**O `shop_api` é um exemplo e não se expõe na rede.** Escuta em `127.0.0.1` por omissão.
