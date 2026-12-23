# ADR 0020 — Bus de comandos

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0020 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0020-command-bus-and-pipeline-behaviors.md)

## Contexto

O Seiva tem um bus opcional para compor validação, autorização, transacção e idempotência à volta de um caso de uso.

## Decisão

**Adiado.** A chamada directa continua a ser a regra. Se três módulos repetirem a mesma sequência, o comportamento comum escreve-se como uma função que recebe e devolve um handler, sem registo nem bus.

## Estado da implementação

Nada construído. Hoje só a idempotência seria candidata, e num só módulo.

## Consequências

Menos uma indirecção para ler, à custa de alguma repetição.
