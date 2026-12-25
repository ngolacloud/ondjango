# ADR 0025 — O que sai também cumpre o esquema

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0025 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0025-wire-schema-serde-fidelity.md)

## Contexto

No Seiva, o risco era o esquema ignorar os atributos do serde. Aqui não há serde: há um mapa construído à mão.

## Decisão

- **No pedido, o esquema é o descodificador**, por isso não há o que divergir.
- **Na resposta, `ondjango_http` compara o que o handler devolve com o esquema de saída**, que é o mesmo que está no OpenAPI. Um campo a mais, a menos ou de outro tipo é um erro que diz o sítio (`body.lines[1].qty`) e os tipos, nunca o valor.
- **A comparação está ligada por omissão.** Quem monta uma aplicação num teste tem-na sem a pedir.
- **Em produção está desligada** (`trusting_answers`). Nessa altura o trabalho já está gravado: um `500` levaria o cliente a repetir um pedido que correu bem. E custa: numa lista de 100 encomendas, a resposta leva 4,7 vezes mais instruções. Numa resposta pequena não se nota.
- `ONDJANGO_CHECK_ANSWERS=on` liga-a no `shop_api`. O `./dev.sh start` já o faz.

## Estado da implementação

Construído em `ondjango_contract.mismatch` e `ondjango_http`. Os testes, a paridade e o ensaio com duas réplicas correm com ela ligada. Nenhuma resposta da loja estava errada.

É mais estrita do que a leitura de um pedido: um cliente pode mandar um id como número ou com zeros à esquerda, mas o documento promete texto, e é texto que tem de sair.

O Seiva compara o esquema com o serde ao compilar. Aqui o mapa é construído à mão, e só se compara uma resposta que alguém peça.

## Consequências

- Um campo errado num caminho que nenhum teste percorre chega a produção.
- Não cobre os erros (`application/problem+json`), que são todos feitos pela mesma função.
