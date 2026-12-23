# ADR 0007 — O esquema do DTO é um valor

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0007 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0007-wire-schema-contract-fidelity.md)

## Contexto

O documento OpenAPI tem de descrever os bytes reais. Em Rust o esquema deriva-se do tipo; a Ayize não tem macros e o `reflect` dá os nomes dos campos sem os tipos.

## Decisão

O esquema escreve-se à mão como um valor (`t_record`, `t_list`, `t_wire_id`…) e **serve para as duas coisas**: descodificar o pedido e gerar o OpenAPI. O corpo de uma escrita é o DTO, sem envelope.

## Estado da implementação

Construído em `pkgs/ondjango_contract` e `pkgs/ondjango_openapi`. A paridade compara o `openapi.json` inteiro com o do Seiva: é igual, menos no nome do serviço.

## Consequências

No pedido, o documento não pode divergir do descodificador, porque são o mesmo valor. Na resposta pode: ver [ADR 0025](0025-wire-schema-serde-fidelity.md). O tipo repete-se entre o esquema e o código que usa o mapa.
