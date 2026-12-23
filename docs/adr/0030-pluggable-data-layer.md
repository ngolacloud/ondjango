# ADR 0030 — Camada de dados substituível

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0030 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0030-pluggable-data-layer.md)

## Contexto

O domínio não deve saber onde os dados ficam.

## Decisão

- A porta é `contract Store { call(op, arg) }`: ler, percorrer, gravar uma transacção, outbox. Devolve `Err` quando o store não consegue responder.
- Há dois adaptadores: em memória, em `ondjango_store`, e PostgreSQL, em `ondjango_postgres`, sobre `sql.postgres` da stdlib. Os repositórios dos módulos são os mesmos nos dois.
- **O commit é uma só chamada**, à função `ondjango.commit`. Tranca as tabelas envolvidas, sempre pela mesma ordem, confirma a revisão de tudo o que foi lido e escreve. Nenhuma transacção fica aberta enquanto corre código de um módulo.
- **Uma ligação por tarefa.** Várias tarefas servem a mesma fila, e isso é o conjunto de ligações (`SHOP_API_DB_CONNECTIONS`, 4 por omissão).
- As linhas são documentos JSON numa tabela comum, e não uma tabela por módulo.
- O esquema é SQL do projecto (`migrations/`), aplicado por quem opera. O serviço não cria tabelas: sem elas, ou sem base de dados, recusa arrancar.
- Uma leitura repete-se se a ligação cair. **Um commit não**: perdida a resposta, não se sabe se foi aplicado. O cliente recebe `500` e repete com a mesma `Idempotency-Key`. No relay repete-se, porque o inbox impede o segundo efeito.
- Não se escreve um ORM.

## Estado da implementação

Construído. Os mesmos testes correm sobre os dois adaptadores, e a paridade com o Seiva também. `apps/shop_api/postgres_e2e.py` corre dois serviços sobre a mesma base de dados, mata um a meio e corta todas as ligações duas vezes: 200 encomendas, cada uma feita e reservada uma só vez.

Medido em 2026-12-24, com a Ayize 0.53.0, o PostgreSQL 16 na mesma máquina e 32 clientes durante 2 s: 7015 leituras e 6749 escritas por segundo em memória, 6203 e 5476 em PostgreSQL. Com 16 ligações não melhora. São ordens de grandeza, de uma só corrida.

## Consequências

- **Duas escritas na mesma tabela e no mesmo âmbito esperam uma pela outra**, em todas as réplicas. É o preço de uma regra simples e correcta.
- Consultar por um campo que não seja a chave obriga a percorrer a tabela. Quando um módulo precisar, abre-se um ADR.
- **Nada apaga as linhas antigas** do inbox e da idempotência.
- Os limites de tempo são postos pelo adaptador: com um endereço `postgres://`, a Ayize não aplica nenhum.
- Sem `sslmode` no endereço, a ligação pode ir em claro. Fora da mesma máquina, usa `sslmode=verify-full`.
