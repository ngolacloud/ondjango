# ADR 0005 — Autorização ao nível do objecto

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0005 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0005-object-level-authorization-bola.md)

## Contexto

Ter permissão para ler encomendas não é ter direito a ler **esta** encomenda. É o primeiro risco da lista OWASP para APIs. No Seiva, `Scoped<T>` só entrega o valor a quem passa pela verificação de dono.

## Decisão

- O inquilino vem sempre do `Principal`, nunca do corpo do pedido.
- Um chamador sem inquilino é recusado: `ondjango_store.tenant(nil)` dá `Err`, e o âmbito global só se obtém por `global_scope()`, escrito à vista e com a razão ao lado ([ADR 0029](0029-bola-lint-fitness-function.md)).
- **O store separa as linhas por âmbito.** Cada inquilino tem as suas tabelas: uma transacção ou leitura feita com o `Scope` de um não alcança as linhas de outro, mesmo que o repositório se esqueça de filtrar.
- O recurso de outro inquilino responde `404`, como se não existisse.
- O evento leva o inquilino de quem o publicou, para o subscritor trabalhar no mesmo.
- A Ayize não tem tipos que obriguem à verificação, por isso a separação fica no store e não num invólucro.

## Estado da implementação

Construído e testado em `ondjango_store` (`Scope.table`, `Tx.within`) e em `orders`. A leitura também exige âmbito: sem inquilino, `GET /v1/orders` responde `422`.

*Corrigido em 2026-12-23.* A primeira versão recebia o âmbito e ignorava-o: um chamador de um inquilino listava e lia as encomendas de outro. O exemplo `shop` do Seiva ainda não filtra estas leituras, e declara-se uma demonstração de um só inquilino.

## Consequências

- O isolamento não depende de cada módulo se lembrar dele. Um adaptador novo ([ADR 0030](0030-pluggable-data-layer.md)) tem de o garantir da mesma forma.
- `inventory` usa o âmbito global por escolha da raiz: **o stock é comum a todos os inquilinos**. Um serviço que precise de o separar passa-lhe o âmbito do pedido.
- Dentro do mesmo inquilino, quem tem a permissão vê tudo. A propriedade por utilizador é uma regra de cada módulo.
