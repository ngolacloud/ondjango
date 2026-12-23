# ADR 0046 — O evento é um contrato publicado

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0046 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0046-typed-event-contract.md)

## Contexto

Quem ouve um evento depende da sua forma, tal como quem chama uma rota.

## Decisão

- O evento declara-se uma vez, na `facade` de quem publica: `ondjango_contract.event("orders.placed.v1", …)`, com a versão no tópico e um esquema feito com os mesmos construtores dos DTO.
- **Quem publica cumpre o esquema à risca.** Um campo em falta, a mais ou do tipo errado faz falhar a transacção inteira: nem o evento nem os dados ficam gravados.
- **Quem ouve é tolerante ao que não conhece.** O relay valida antes de chamar o subscritor, deixa cair os campos que o esquema não declara, e manda para as *dead letters* o que não o cumpre. Assim, acrescentar um campo não exige um tópico novo.
- Uma mudança incompatível é um tópico novo, publicado ao lado do antigo.
- O arranque recusa um tópico sem versão, dois donos do mesmo tópico, e um subscritor de um tópico que ninguém publica.

## Estado da implementação

Construído. Os três eventos estão nas facades: `orders.placed.v1`, `inventory.received.v1` e `inventory.reserved.v1`. O catálogo, com o JSON Schema de cada um, está em `apps/shop_api/events.json`. Gera-se com `ayize run src/events.az`, e um teste compara os dois: ninguém muda um evento sem que isso apareça na revisão.

Em relação ao Seiva 0.5.1: o corpo de `orders.placed.v1` tem os mesmos campos. O Seiva ainda publica os de `inventory` sem versão no nome (`inventory.received`), por isso esses tópicos são diferentes. Ninguém os ouve, em nenhum dos dois.

## Consequências

- Validar custa cerca de 30 µs de processador numa escrita que publica um evento (+13 %, em memória). As leituras não pagam.
- O teste diz que um evento mudou, não se a mudança é compatível: isso decide quem revê.
- Durante uma actualização com várias réplicas, uma versão antiga que receba um evento de forma incompatível põe-no nas *dead letters*, depois das três tentativas. Ainda não há comando para os repor.
