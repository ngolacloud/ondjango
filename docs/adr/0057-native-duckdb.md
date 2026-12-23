# ADR 0057 — DuckDB para análise

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0057 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0057-native-duckdb.md)

## Contexto

Relatórios pesados não devem correr na base de dados que serve os pedidos.

## Decisão

**Adiado.** Se for preciso, um pacote opcional liga a `libduckdb` pelo `ffi` da Ayize, só para leitura, e nunca escreve num ficheiro que não criou.

## Estado da implementação

Nada construído, nem há dados para analisar.

## Consequências

A Ayize lê CSV e tem tabelas em memória, o que chega para relatórios pequenos.
