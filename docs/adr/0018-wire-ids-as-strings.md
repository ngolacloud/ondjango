# ADR 0018 — Identificadores como texto

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0018 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0018-wire-ids-as-strings.md)

## Contexto

Um número JSON acima de 2^53 perde precisão em JavaScript, e os ids têm 128 bits.

## Decisão

Um id viaja como texto decimal (`t_wire_id`). À entrada aceita-se também um número. **Por dentro também é texto**, porque a Ayize não tem inteiros acima de 64 bits.

## Estado da implementação

Construído e testado, incluindo o máximo de `u128`, o valor seguinte e zeros à esquerda.

## Consequências

Não se fazem contas com ids. Um id numérico acima de `i64::MAX` só é aceite como texto.
