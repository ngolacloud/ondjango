# ADR 0100 — Nome próprio, mesmo contrato HTTP

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Dois projectos com o mesmo nome em linguagens diferentes confundem quem procura o Seiva em Rust. Mas um cliente do Seiva deve poder falar com os dois.

## Decisão

- O projecto chama-se **Ondjango** e os pacotes `ondjango_*`.
- O contrato no fio **não muda**: os tipos de erro continuam `urn:seiva:*` e a extensão OpenAPI `x-seiva-requires`.
- O serviço apresenta-se como «Ondjango service», com a versão do Ondjango e não a do Seiva.
- Os ADR 0001 a 0060 têm o número do ADR do Seiva de que partem. Os próprios começam em 0100.

## Estado da implementação

Construído. No `openapi.json`, a paridade só aceita duas diferenças: o título e a versão do serviço.

## Consequências

Mudar um `urn:seiva:*` aqui parte clientes. Decide-se primeiro no Seiva.
