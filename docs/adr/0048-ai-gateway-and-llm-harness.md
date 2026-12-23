# ADR 0048 — Gateway de IA

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0048 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0048-ai-gateway-and-llm-harness.md)

## Contexto

Um produto que usa modelos envia dados para fora e deixa um modelo agir.

## Decisão

Um só caminho para qualquer modelo: rotas com nome em vez de ids de modelos, residência dos dados declarada, limites por inquilino, e as facades expostas como ferramentas **com a identidade de quem chama**.

## Estado da implementação

Nada construído. É onde a Ayize parte à frente: traz `agent`, `rag`, `serve` e leitura de SSE na stdlib.

## Consequências

O fluxo de resposta ao cliente espera pelo [ADR 0031](0031-native-realtime-ws-sse.md). Este é o candidato natural a ter primeiro no Ondjango algo que não seja um port.
