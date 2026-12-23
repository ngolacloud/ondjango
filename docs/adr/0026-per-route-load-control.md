# ADR 0026 — Controlo de carga por rota

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0026 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0026-per-route-load-control.md)

## Contexto

Uma rota lenta não pode consumir o serviço inteiro.

## Decisão

Cada rota pode declarar um tempo máximo (`504`) e um número máximo de pedidos em curso (`503` com `Retry-After`). Nunca se põe em fila. Aplica-se depois da autenticação.

## Estado da implementação

Só existem limites globais: 1024 ligações, e os do `http.serve` da Ayize para tempo e tamanho do pedido.

## Consequências

O contador por rota vive na tarefa dona do estado, por isso cada pedido limitado custa mais uma ida e volta a ela.
