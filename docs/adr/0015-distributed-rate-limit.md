# ADR 0015 — Limitador de taxa partilhado

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0015 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0015-distributed-rate-limit.md)

## Contexto

Com N réplicas, um limitador por processo deixa passar N vezes o limite.

## Decisão

- `ONDJANGO_RATE_LIMIT_SHARED=true` faz com que as réplicas partilhem um só limite, guardado no PostgreSQL do [ADR 0030](0030-pluggable-data-layer.md). É opcional: sem isso, vale o limite por processo ([ADR 0012](0012-cloud-native-health-and-limits.md)).
- A porta é uma pergunta, `call("hit", (client, most, window_ms))`, que responde 0 ou os milissegundos a esperar. Contar e expirar é uma só instrução, `ondjango.hit`, e só conta o relógio da base de dados.
- O limite do processo decide primeiro. Quando o partilhado recusa um cliente, a réplica lembra-se até a janela acabar: insistir não custa nada à base de dados.
- **Se a base de dados não responder, o pedido passa**, e cada réplica fica com o seu próprio limite. O limitador espera no máximo cerca de 500 ms por uma resposta e depois não volta a tentar durante 2 s.
- O limitador tem duas ligações só suas, para não esperar pelas do store nem as ocupar.

### Porque não Redis

O Seiva usa Redis e rejeitou o PostgreSQL, por custar uma ida à base de dados em cada pedido e por prender o limitador à saúde dela. A Ayize não traz cliente Redis, e escrevê-lo aqui seria manter um protocolo de rede. Os dois problemas ficam menores com o que está acima: quem já passou o limite não chega à base de dados, e uma base de dados em baixo não prende os pedidos. A porta não sabe o que está por trás, por isso um adaptador Redis pode entrar depois sem mudar o resto.

## Estado da implementação

Construído: `Limiter` em `pkgs/ondjango_postgres`, a migração `0002_rate_limits.sql`, e `App.sharing` em `pkgs/ondjango_http`. O serviço recusa arrancar com a partilha ligada se faltar a base de dados ou a migração.

O `postgres_e2e.py` lança 400 pedidos ao mesmo tempo contra duas réplicas com um limite de 60: passam exactamente 60. Sem a base de dados passam 60 em cada uma.

## Consequências

- Cada pedido aceite custa mais uma ida à base de dados: numa leitura, cerca de 10 a 15 % menos pedidos por segundo com 32 ligações e a base de dados na mesma máquina. Com a base de dados longe, soma-se o tempo da rede.
- Quando a base de dados fica presa, os pedidos que estiverem à espera do limitador demoram até cerca de meio segundo, e isso repete-se de 2 em 2 s enquanto durar.
- Não há a opção do Seiva de recusar tudo quando o store falha.
- A tabela é `UNLOGGED`: se a base de dados cair, as contagens recomeçam do zero. Os clientes antigos apagam-se a cada janela. Dentro de uma janela, a tabela cresce com o número de clientes diferentes.
- A chave do cliente é guardada como SHA-256. Serve para ser curta e sempre válida, não para esconder o endereço.
