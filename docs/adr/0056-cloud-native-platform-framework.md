# ADR 0056 — Fronteira dos pacotes e serviços separados

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0056 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0056-cloud-native-platform-framework.md)

## Contexto

O Seiva redesenhou-se à volta de um núcleo sem entrada nem saída, com serviços criados por composição.

## Decisão

- **Núcleo sem E/S:** `ondjango_contract` não importa nada. `ondjango_openapi` importa só o contrato.
- **Separar um serviço é escrever outra raiz** em `apps/`, com os mesmos módulos. Nenhum módulo muda.
- Não há ORM nativo nem componente git.
- Uma capacidade só conta como entregue quando `apps/` a usa.

## Estado da implementação

O primeiro ponto está construído, mas o lint só verifica `shop/`, não `pkgs/`. Não há segunda raiz: **a separação ainda não foi provada**.

## Consequências

A prova pede um relay entre processos, logo um broker ou a base de dados do [ADR 0030](0030-pluggable-data-layer.md).
