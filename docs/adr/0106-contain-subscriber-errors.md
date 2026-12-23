# ADR 0106 — Conter os erros dos subscritores

- Estado: Proposto
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Um subscritor que divide por zero termina a tarefa do relay, e nenhum evento volta a ser entregue. Um `Err` devolvido já é tratado; um erro de execução não.

## Decisão

A entrega corre dentro de `task.guard`, que transforma o erro num `Err`. A partir daí é uma falha como as outras: repete-se e, ao fim de três vezes, vai para as *dead letters*.

## Estado da implementação

Experimentado e não aplicado. Numa cópia, com a Ayize do `main`, o relay sobrevive e o evento vai para as *dead letters*; sem isto, morre. O `task.guard` (AEP-0042) está no `main` da Ayize e não na 0.53.0.

## Consequências

Aplica-se quando sair a versão da Ayize que o traz, que passa a ser a mínima.
