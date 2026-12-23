# ADR 0010 — Contrato de integração de extensões

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0010 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0010-extension-integration-contract.md)

## Contexto

Instalar uma extensão é declarar a dependência **e** montá-la no sítio certo, antes das camadas de segurança.

## Decisão

Uma extensão é um pacote que oferece `mount(…)` com o mesmo tipo dos módulos. Entra na lista de `ondjango_http.app`, por isso passa sempre pela autenticação e pelos cabeçalhos de segurança. Não corre código ao instalar. Uma ferramenta que edite a raiz só se escreve quando houver uma segunda extensão.

## Estado da implementação

O ponto de montagem existe (`ondjango_http.mount`). Não há extensões nem ferramenta.

## Consequências

Instalar são duas linhas à mão, visíveis na revisão.
