# ADR 0021 — Eventos no processo e coreografia

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0021 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0021-in-process-event-bus-and-choreography.md)

## Contexto

Os módulos cooperam por eventos e não por chamadas, para poderem ser separados sem se reescreverem.

## Decisão

- O evento publica-se dentro da transacção e vai para o outbox com os dados.
- Um relay lê o outbox e entrega a cada subscritor numa transacção própria, com a entrada do inbox lá dentro. Uma repetição não tem segundo efeito.
- Ao fim de três tentativas, o evento vai para as *dead letters* e não prende os seguintes.
- Só a raiz de composição sabe quem ouve o quê.

## Estado da implementação

Construído e testado: `orders.placed.v1` reserva stock (`apps/shop_api/src/shop.az`). Os eventos de `inventory` são publicados e ninguém os ouve. Não há relay para um broker. **Um erro de execução num subscritor derruba o relay** até o [ADR 0106](0106-contain-subscriber-errors.md) estar aplicado.

## Consequências

Entrega pelo menos uma vez, com um só efeito.
