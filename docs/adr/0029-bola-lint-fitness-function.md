# ADR 0029 — Lint do âmbito global

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0029 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0029-bola-lint-fitness-function.md)

## Contexto

Um âmbito global escrito num caso de uso contorna o isolamento entre inquilinos.

## Decisão

- **Um módulo nunca nomeia `global_scope`**, em nenhuma das camadas e nem com comentário. Recebe o âmbito de quem compõe a aplicação.
- **Fora dos módulos** (`apps/` e `pkgs/`), cada uso leva `// ondjango:allow-global — razão`, na mesma linha ou num comentário na linha de cima. Só um uso por linha, para cada um ter a sua razão.
- **Um módulo também não muda o inquilino de um âmbito.** `scope.tenant = nil` dava o âmbito global sem dizer o nome, e a Ayize deixa mudar os campos de uma `struct` a quem a recebe.
- Os testes ficam de fora: usam o âmbito global para preparar dados.

A proposta aceitava o comentário em `interface`. Não é preciso: nenhum módulo pode importar o store, por isso o âmbito vem sempre de fora.

## Estado da implementação

Construído no `lint.az`, que a CI corre. Há três usos, e esta é a lista para rever:

```sh
git grep -A1 'ondjango:allow-global' -- '*.az' ':!lint.az'
```

No Seiva o comentário serve também dentro da camada `application`. Lá a regra só cobre os módulos; aqui cobre também a raiz, que é onde o âmbito se escolhe.

## Consequências

- O lint lê linhas e não o programa. Qualquer linha com o nome conta, mesmo dentro de um texto, para que nada o esconda; só um comentário sozinho na linha não conta.
- Um campo mudado por outro caminho não é visto: por exemplo, uma função de `pkgs/` que mude o `tenant` a pedido de um módulo. A garantia completa exigia que a Ayize tivesse campos que só o próprio módulo pode mudar.
- O store já respeita o âmbito ([ADR 0005](0005-object-level-authorization-bola.md)), e recusa qualquer valor que não seja um `Scope` seu.
