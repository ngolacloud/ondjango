# ADR 0060 — Persistência gerada

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0060 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0060-generated-persistence.md)

## Contexto

O adaptador de base de dados de um módulo é quase sempre igual, e cada peça esquecida falha em silêncio.

## Decisão

Se o adaptador PostgreSQL do [ADR 0030](0030-pluggable-data-layer.md) deixar cada repositório tão curto como os actuais, **não se gera nada**: o repositório de hoje tem 23 a 30 linhas e não muda. Só as migrações são escritas à mão.

## Estado da implementação

O [ADR 0030](0030-pluggable-data-layer.md) está feito e os repositórios não mudaram uma linha: a condição verifica-se. Falta aprovar a decisão.

## Consequências

Se a base de dados não estiver pronta, o serviço recusa arrancar. Nunca recua para a memória.
