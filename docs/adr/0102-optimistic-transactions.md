# ADR 0102 — Transacções optimistas

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Com o estado noutra tarefa, um trinco pedido por um caso de uso ficaria preso se essa tarefa morresse.

## Decisão

- A transacção lê com a revisão de cada linha e junta escritas e eventos em memória.
- O commit é **uma só mensagem**. O dono aplica tudo, ou nada se alguma revisão mudou.
- Em conflito, o caso de uso corre de novo, com espera crescente, até 50 vezes.

## Estado da implementação

Construído e testado, incluindo um conflito provocado. Com 50 clientes a disputar 300 unidades, houve exactamente 300 reservas.

## Consequências

**O corpo de uma transacção pode correr mais do que uma vez**: não pode ter efeitos fora dela. Percorrer uma tabela entra em conflito com qualquer escrita nessa tabela.
