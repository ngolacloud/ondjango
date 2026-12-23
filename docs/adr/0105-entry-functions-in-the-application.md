# ADR 0105 — As funções de entrada ficam na aplicação

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Na Ayize, `spawn` e `http.serve` só encontram funções de topo do **programa principal** (`E0575`, `E0531`). Uma biblioteca não pode ser dona do ciclo do servidor.

## Decisão

Cada aplicação escreve três funções em `main.az`: `on_request`, `relay` e `listen`. São uma ou duas linhas, e só chamam a framework. Nenhuma lógica fica lá.

## Estado da implementação

Construído em `apps/shop_api/src/main.az`.

## Consequências

É repetição imposta pela linguagem. Se a Ayize levantar o limite, as três passam para `ondjango_http`.
