# ADR 0045 — Pedidos de saída guardados

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: [ADR 0045 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0045-egress-ssrf-guard.md)

## Contexto

Um endereço dado por um utilizador pode apontar para dentro da rede.

## Decisão

- Usa-se o cliente HTTP da Ayize, que recusa destinos internos por omissão. Não se escreve outro.
- Uma excepção é por host, em `allow_hosts`, e fica na configuração da raiz. Nunca vem de um pedido.
- Os módulos não importam `http` nem `net`: o `lint.az` só o permite a `interface` e `infrastructure`.

## Estado da implementação

A guarda é da linguagem e a regra do lint existe. O Ondjango ainda não faz pedidos de saída. Lido no código da 0.53.0: o cliente liga-se ao mesmo endereço IP que validou, por isso uma resposta DNS diferente não o contorna, e não segue redireccionamentos, devolve o `3xx`.

## Consequências

Seguir um redireccionamento é decisão de quem chama, que volta a passar pela guarda. Não há lista de destinos proibidos configurável, como no Seiva.
