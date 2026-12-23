# ADR 0005 — Autorização ao nível do objecto

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0005 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0005-object-level-authorization-bola.md)

## Contexto

Ter permissão para ler encomendas não é ter direito a ler **esta** encomenda. É o primeiro risco da lista OWASP para APIs. No Seiva, `Scoped<T>` só entrega o valor a quem passa pela verificação de dono.

## Decisão

- O inquilino vem sempre do `Principal`, nunca do corpo do pedido.
- Um chamador sem inquilino é recusado: `ondjango_store.tenant(nil)` dá `Err`, e o âmbito global só se obtém por `global_scope()`, escrito à vista.
- **O store passa a separar as linhas por âmbito.** Uma leitura feita com `Scope` de um inquilino não vê as linhas de outro, sem o módulo ter de filtrar.
- A Ayize não tem tipos que obriguem à verificação, por isso a separação fica no store e não num invólucro.

## Estado da implementação

**Atenção: a leitura entre inquilinos não está protegida.** Os dois primeiros pontos estão construídos e testados. O terceiro não: `UnitOfWork.transaction` recebe o âmbito e ignora-o, e `read` nem o recebe. Medido em 2026-12-23: um chamador do inquilino `beta`, com `orders.read`, lista e lê as encomendas do inquilino `alpha`. O exemplo `shop` do Seiva também não filtra estas leituras, e declara-se uma demonstração de um só inquilino.

## Consequências

Até o terceiro ponto estar feito, um serviço Ondjango só serve um inquilino por processo. É a primeira coisa a construir.
