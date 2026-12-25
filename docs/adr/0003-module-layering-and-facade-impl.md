# ADR 0003 — Camadas do módulo e onde se liga a facade

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0003 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0003-module-layering-and-facade-impl.md)

## Contexto

Cinco camadas com dependências num só sentido. Em Rust é o grafo de crates que o garante; a Ayize resolve um `import` de qualquer pacote que a **aplicação** declare, por isso uma dependência proibida corre na mesma.

## Decisão

- Um pacote por camada: `<módulo>_{facade,domain,application,infrastructure,interface}`.
- `domain` não importa nada. `facade` importa só `ondjango_contract`. `application` importa `domain` e `facade`. `infrastructure` importa `domain`. `interface` importa `application`, `facade` e `ondjango_contract`.
- Só `interface` e `infrastructure` podem usar a stdlib.
- O serviço implementa o `contract` da facade; `facade.bind` liga os dois e traduz os erros em `Problem`.
- A regra é imposta pelo `lint.az`, que lê os `import` e os `Ayize.toml`.

## Estado da implementação

Construído. O `check.sh` corre o `lint.az` sobre os pacotes de `shop/` e de `examples/`. Um módulo pequeno pode ser um só pacote ([ADR 0058](0058-lite-module-shape.md)).

## Consequências

A garantia é a do lint e não a do compilador: quem não o correr não a tem. Por isso ele faz parte da CI.
