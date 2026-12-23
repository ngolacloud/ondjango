# ADR 0058 — Módulo num só pacote

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0058 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0058-lite-module-shape.md)

## Contexto

Cinco pacotes para um módulo pequeno é muita cerimónia.

## Decisão

Um módulo pode ser um pacote com cinco ficheiros, um por camada. O `lint.az` aplica-lhes a mesma regra, lida dos `import`. Os cinco pacotes continuam a ser a forma por omissão.

## Estado da implementação

Nada construído. Precisa de uma versão da Ayize com a correcção do `ayize build` (angolardevops/ayize#566): na 0.53.0, o executável não leva os ficheiros internos de um pacote.

## Consequências

O nome do módulo tem de ir no nome do ficheiro (`orders_domain.az`), porque um `import` procura primeiro ao lado.
