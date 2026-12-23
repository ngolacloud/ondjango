# ADR 0022 — Dados iniciais em CSV

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0022 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0022-seed-and-demo-data-as-csv.md)

## Contexto

Há dados que todos os ambientes precisam e outros só para mostrar o serviço a funcionar.

## Decisão

Cada módulo pode trazer `seed/*.csv` e `demo/*.csv`. Os primeiros carregam em cada arranque, sem eventos, e repetir não duplica. Os segundos só em desenvolvimento, pela facade, para correrem as regras reais. O id deriva da chave do CSV.

## Estado da implementação

Nada construído. A stdlib já traz `csv.parse_with_header`.

## Consequências

O cálculo do id do Seiva usa FNV-1a de 128 bits, que a Ayize não faz com inteiros. Será o SHA-256 truncado, por isso os ids **não** serão iguais aos do Seiva.
