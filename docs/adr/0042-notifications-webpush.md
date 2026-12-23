# ADR 0042 — Notificações

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0042 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0042-notifications-webpush.md)

## Contexto

O mesmo aviso pode ir para a aplicação, para o telemóvel ou por correio.

## Decisão

Uma caixa de entrada por utilizador, alimentada por eventos, com preferências por tipo e canal. Cada canal é um adaptador, e o produtor do evento não os conhece.

## Estado da implementação

Nada construído. A caixa de entrada só precisa do [ADR 0030](0030-pluggable-data-layer.md). O Web Push está bloqueado (ECDH e AES-GCM), e o aviso ao vivo espera pelo [ADR 0031](0031-native-realtime-ws-sse.md).

## Consequências

Começa pela caixa de entrada consultada pelo cliente.
