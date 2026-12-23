# ADR 0011 — Idempotência durável

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0011 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0011-durable-idempotency.md)

## Contexto

Repetir um `POST` depois de um timeout não pode criar duas encomendas.

## Decisão

- A chave combina inquilino, sujeito, método, caminho e `Idempotency-Key`, cada parte com o seu comprimento, para não haver colisões.
- A resposta guardada e a escrita do domínio vão **na mesma transacção**.
- A mesma chave com outro conteúdo é `409`.
- O registo expira ao fim de 24 horas.

## Estado da implementação

Construído e testado em `orders_interface`. É durável com PostgreSQL ([ADR 0030](0030-pluggable-data-layer.md)), e vale entre réplicas. **Falta** passar o código para um pacote comum, porque hoje só `orders` o tem, e apagar os registos expirados.

## Consequências

Em concorrência, a transacção optimista ([ADR 0102](0102-optimistic-transactions.md)) garante um só efeito. Com o store em memória, perde-se tudo ao reiniciar.
