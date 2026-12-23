# ADR 0025 — O que sai também cumpre o esquema

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0025 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0025-wire-schema-serde-fidelity.md)

## Contexto

No Seiva, o risco era o esquema ignorar os atributos do serde. Aqui não há serde: há um mapa construído à mão.

## Decisão

No pedido, o esquema **é** o descodificador, por isso não há o que divergir. Na resposta, os testes passam o corpo pelo mesmo esquema de saída que está no OpenAPI. Em produção não se valida, pelo custo.

## Estado da implementação

O pedido está feito. A resposta não: `to_dto` devolve um mapa que ninguém compara com `m.output`. Só a paridade com o Seiva o verifica, e só nos casos que cobre.

## Consequências

Um campo mal escrito numa resposta só se nota na paridade.
