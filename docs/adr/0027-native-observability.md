# ADR 0027 — Observabilidade

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0027 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0027-native-observability.md)

## Contexto

Sem métricas nem rastos, um problema em produção investiga-se às cegas.

## Decisão

- Logs estruturados e `X-Request-Id` em todas as respostas.
- `/metrics` em formato Prometheus, **noutro endereço** (`ONDJANGO_METRICS_ADDR`; sem ele, desligado). A rota é a do modelo (`/v1/orders/{id}`), nunca o caminho concreto; um verbo inventado é `OTHER`; o inquilino não é etiqueta. O número de séries fica limitado.
- As séries que o Seiva já tem usam os nomes, as etiquetas e os intervalos dele (`seiva_http_…`, `seiva_worker_…`), para o mesmo painel servir os dois. As próprias começam por `ondjango_`.
- O `traceparent` do pedido segue no evento, para o rasto atravessar o outbox. O que o subscritor publica pertence ao mesmo rasto.

| Série | Diz |
|---|---|
| `seiva_http_requests_total`, `seiva_http_request_duration_seconds` | pedidos e tempo, por método, rota e classe de estado |
| `seiva_http_requests_rejected_total` | respostas 403, 429, 503 e 504 |
| `seiva_http_requests_in_flight` | pedidos a decorrer |
| `seiva_worker_{passes,processed,errors}_total` | voltas do relay, eventos tratados e os que foram para as *dead letters* |
| `ondjango_outbox_waiting`, `ondjango_outbox_oldest_seconds` | eventos por entregar, e a idade do mais antigo |
| `ondjango_dead_letters` | eventos que nenhum subscritor conseguiu tratar |
| `ondjango_store_up` | se o store respondeu há menos de 15 s |

## Estado da implementação

Construído em `pkgs/ondjango_metrics`: o estado de uma tarefa só sua ([ADR 0101](0101-state-lives-in-one-task.md)), a quem as outras contam sem esperar resposta. Um erro num handler acaba o pedido, por isso a contagem corre num `defer`: o `postgres_e2e.py` tira a base de dados ao serviço e exige que os 500 apareçam. As sondas de saúde não contam, como no Seiva.

O outbox é medido de 5 em 5 segundos, à parte do `/metrics`: uma base de dados presa não esconde as métricas que o diriam. Precisa da migração `0003_event_trace.sql`; uma réplica ainda por actualizar continua a funcionar com ela.

## Consequências

- `/metrics` não pede credencial. O endereço tem de ser interno.
- Custa cerca de 19 µs de processador por pedido (+10 % numa leitura em memória, com a Ayize 0.54.0).
- **O relay parado nota-se**: `seiva_worker_passes_total` deixa de crescer. Um subscritor que rebenta ou que nunca acaba já não o pára ([ADR 0106](0106-contain-subscriber-errors.md), [ADR 0026](0026-per-route-load-control.md)).
- Os pedidos que o servidor HTTP recusa antes do nosso código (corpo grande de mais, pedido mal formado) não são contados.
- O serviço passa o rasto adiante mas não envia *spans*: OTLP fica para quando houver cliente em Ayize.
