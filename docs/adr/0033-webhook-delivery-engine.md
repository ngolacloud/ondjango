# ADR 0033 — Entrega de webhooks

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0033 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0033-webhook-delivery-engine.md)

## Contexto

Avisar um sistema externo exige assinar, repetir e desistir com critério.

## Decisão

Um registo por entrega, criado na transacção do evento. O corpo é assinado com HMAC-SHA256 no formato Standard Webhooks, com os mesmos cabeçalhos do Seiva. Repete-se com espera crescente até um máximo, e depois vai para *dead letters*. Um destino que falha muito é suspenso.

## Estado da implementação

Nada construído. A stdlib tem o HMAC e um cliente HTTP que recusa destinos internos ([ADR 0045](0045-egress-ssrf-guard.md)).

## Consequências

Depende dos [ADR 0030](0030-pluggable-data-layer.md) e [0034](0034-durable-job-queue.md) para não perder entregas ao reiniciar.
