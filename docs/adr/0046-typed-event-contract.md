# ADR 0046 — O evento é um contrato publicado

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0046 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0046-typed-event-contract.md)

## Contexto

Quem ouve um evento depende da sua forma, tal como quem chama uma rota.

## Decisão

- O tópico declara-se uma vez, na `facade` de quem publica, com versão no nome.
- O corpo tem um esquema, com os mesmos construtores dos DTO. O relay valida-o antes de chamar o subscritor.
- Uma mudança incompatível é um tópico novo.

## Estado da implementação

Só `orders.placed.v1` está na facade, e sem esquema. `inventory.received` e `inventory.reserved` são textos dentro do caso de uso, sem versão.

## Consequências

Enquanto não houver esquema, um campo renomeado só falha quando o evento chega ao subscritor.
