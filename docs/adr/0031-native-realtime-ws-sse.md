# ADR 0031 — Tempo real

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0031 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0031-native-realtime-ws-sse.md)

## Contexto

Notificações e painéis ao vivo precisam de manter ligações abertas.

## Decisão

O desenho é o do Seiva: um hub por tópico, autenticação antes de abrir o fluxo, fila limitada por ligação e corte de quem não acompanha. SSE primeiro, WebSocket depois.

## Estado da implementação

Bloqueado: o handler do `http.serve` devolve a resposta inteira. Não há forma de enviar aos poucos nem de mudar de protocolo. O cliente (`http.stream`) já lê SSE.

## Consequências

Até lá, quem precisa de actualizações consulta periodicamente.
