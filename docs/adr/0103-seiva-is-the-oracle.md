# ADR 0103 — O Seiva em Rust é o juiz

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Dois projectos que dizem ter o mesmo contrato divergem se ninguém os comparar.

## Decisão

- `parity/check.py` envia os mesmos pedidos aos dois serviços e compara o estado, os cabeçalhos do contrato e o corpo.
- As diferenças aceites estão em `parity/known.json`, cada uma com a razão.
- Uma diferença nova falha. **Uma que deixe de existir também**, para a lista não envelhecer.
- A versão e o commit do Seiva são fixos, em `versions.env`. Mudam-se de propósito, e a paridade diz o que mudou.

## Estado da implementação

Construído: 53 verificações, 44 iguais, 9 diferenças declaradas. A CI compila o `shop-api` do Seiva num commit fixo e corre a paridade em cada PR.

## Consequências

O juiz também erra: o que o Seiva faz mal, a paridade aprova. A leitura entre inquilinos ([ADR 0005](0005-object-level-authorization-bola.md)) passou por ela sem se notar. O que é de segurança tem testes próprios.
