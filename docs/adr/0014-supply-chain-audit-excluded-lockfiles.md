# ADR 0014 — Cadeia de fornecimento

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0014 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0014-supply-chain-audit-excluded-lockfiles.md)

## Contexto

No Seiva, parte das dependências ficava fora da auditoria por estar fora do workspace.

## Decisão

- O Ondjango **não tem dependências de terceiros**: só a stdlib da Ayize e pacotes deste repositório.
- A primeira que entrar vem por git, com `tag`, e o `Ayize.lock` passa a ser versionado, com o commit e o checksum.
- A CI fixa a versão da Ayize e confere o SHA-256 do binário que descarrega.

## Estado da implementação

Hoje o `Ayize.lock` está no `.gitignore`, o que é correcto só porque todas as dependências são locais.

## Consequências

O que há a auditar é a própria Ayize, no repositório dela.
