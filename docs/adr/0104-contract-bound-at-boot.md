# ADR 0104 — O contrato verifica-se no arranque

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Em Rust, um método da facade sem implementação não compila. A Ayize não tem macros nem esse erro.

## Decisão

- A facade é um valor, e `bind` liga-a a um mapa de handlers. Falta ou excesso é `Err`.
- O `main` constrói todos os módulos antes de abrir a porta: um contrato incompleto impede o arranque, não o primeiro pedido.
- Depois disso, cada pedido constrói só o módulo de que precisa. A composição não sobrevive entre pedidos, e construir todos custava metade do tempo de cada um.

## Estado da implementação

Construído e testado (`App.build_all`, `ondjango_http.mount`).

## Consequências

O caminho de cada módulo escreve-se na raiz e na facade. Se não baterem certo, o arranque falha.
