# ADR 0027 — Observabilidade

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0027 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0027-native-observability.md)

## Contexto

Sem métricas nem rastos, um problema em produção investiga-se às cegas.

## Decisão

- Logs estruturados e `X-Request-Id` em todas as respostas.
- `/metrics` em formato Prometheus, **noutro endereço**, com a rota pelo seu modelo (`/v1/orders/{id}`) e nunca pelo caminho concreto. O inquilino não é etiqueta.
- O `traceparent` do pedido segue no evento, para o rasto atravessar o outbox.

## Estado da implementação

Só o primeiro ponto está feito. O módulo `metrics` da Ayize é de avaliação de modelos, não de serviços.

## Consequências

O formato Prometheus é texto e escreve-se em Ayize. OTLP fica para quando houver cliente.
