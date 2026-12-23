# ADR 0107 — Um repositório, pacotes por caminho

- Estado: Aceite, construído em parte
- Data: 2026-12-23
- Origem: própria do Ondjango

## Contexto

Uma dependência git na Ayize aponta para um repositório inteiro. A documentação não prevê um pacote numa subpasta.

## Decisão

- Os pacotes, os módulos de exemplo e a aplicação vivem neste repositório e dependem uns dos outros por caminho.
- Quem quiser usar o Ondjango clona-o, ou junta-o como submódulo, e aponta para `pkgs/`.
- Não se publica cada pacote no seu repositório: mudam juntos.
- Fixa-se a versão da Ayize na CI. Hoje é a 0.53.0.

## Estado da implementação

Construído. **Não há ainda uma forma cómoda de instalar.** Suportar subpastas em dependências git é um pedido a fazer à Ayize.

## Consequências

Uma versão do Ondjango é uma tag deste repositório.
