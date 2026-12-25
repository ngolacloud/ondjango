# ADR 0058 — Módulo num só pacote

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0058 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0058-lite-module-shape.md)

## Contexto

Cinco pacotes para um módulo pequeno é muita cerimónia.

## Decisão

Um módulo pode ser um pacote com cinco ficheiros, um por camada. O `lint.az` aplica-lhes a mesma regra, lida dos `import`. Os cinco pacotes continuam a ser a forma por omissão.

## Estado da implementação

Nada construído. O que o impedia, o `ayize build` esquecer os ficheiros internos de um pacote, está corrigido na Ayize 0.54.0 (angolardevops/ayize#566).

## Consequências

O nome do módulo tem de ir no nome do ficheiro (`orders_domain.az`), porque um `import` procura primeiro ao lado.
