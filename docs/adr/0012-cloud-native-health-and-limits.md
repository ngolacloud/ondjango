# ADR 0012 — Sondas de saúde e limites

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0012 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0012-cloud-native-health-and-limits.md)

## Contexto

Um orquestrador reinicia ou retira o serviço conforme estas respostas. Uma dependência em baixo não pode provocar reinícios em cadeia.

## Decisão

- `/health/live` nunca consulta dependências.
- `/health/ready` passa a consultar as dependências críticas, com a resposta guardada por um tempo curto.
- As sondas ficam fora do limitador de taxa.
- O limitador é por processo e diz que o é ([ADR 0015](0015-distributed-rate-limit.md)).

## Estado da implementação

As duas rotas existem e não pedem credencial, mas respondem sempre `200`: **`/health/ready` ainda não consulta a base de dados** ([ADR 0030](0030-pluggable-data-layer.md)), nem há estado «a parar». **O limitador de taxa não existe**, ao contrário do Seiva, que o liga por omissão. O número de ligações é limitado a 1024.

## Consequências

Atrás de um proxy que limite a taxa, serve. Exposto directamente, não.
