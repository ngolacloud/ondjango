# ADR 0012 — Sondas de saúde e limites

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0012 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0012-cloud-native-health-and-limits.md)

## Contexto

Um orquestrador reinicia ou retira o serviço conforme estas respostas. Uma dependência em baixo não pode provocar reinícios em cadeia.

## Decisão

- `/health/live` nunca consulta dependências: reiniciar o serviço não traz de volta uma base de dados.
- `/health/ready` consulta o store no máximo de 2 em 2 segundos, pergunte quem perguntar. Uma verificação que demora mais do que isso conta como «não».
- Ao receber `SIGTERM` ou `SIGINT`, `/health/ready` passa logo a `503` (`draining`), e o serviço continua a atender durante alguns segundos antes de parar. Um segundo sinal termina-o.
- Cada cliente tem um limite de pedidos por janela fixa: 300 por minuto, ligado por omissão. O excedente recebe `429` com `Retry-After`.
- Cliente é o par inquilino e endereço, ou só o endereço se não houver credencial válida. Um token errado também conta: adivinhar tokens é o que mais precisa de limite.
- As sondas ficam fora do limitador.
- O limitador é por processo; as réplicas podem partilhar um limite ([ADR 0015](0015-distributed-rate-limit.md)).

| Variável | Omissão | |
|---|---|---|
| `ONDJANGO_RATE_LIMIT_MAX_REQUESTS` | 300 | 0 desliga |
| `ONDJANGO_RATE_LIMIT_WINDOW_SECS` | 60 | |
| `ONDJANGO_RATE_LIMIT_SHARED` | `false` | [ADR 0015](0015-distributed-rate-limit.md) |
| `ONDJANGO_TRUST_FORWARDED_FOR` | `false` | `true` **só** atrás de um proxy de confiança: usa a última entrada de `X-Forwarded-For` |
| `ONDJANGO_SHUTDOWN_DRAIN_SECS` | 5 | quanto tempo atende depois do sinal |

Um valor inválido impede o arranque.

## Estado da implementação

Construído em `pkgs/ondjango_edge`: o estado de uma tarefa só sua ([ADR 0101](0101-state-lives-in-one-task.md)), separada da do store para que uma base de dados lenta não atrase o limitador. A comparação com o Seiva esgota o limite nos dois e exige que recusem o mesmo pedido com a mesma resposta. O `postgres_e2e.py` tira a base de dados a uma réplica e exige `503`, `/health/live` a `200`, e a recuperação sem reinício.

A tabela de clientes guarda no máximo 100 000, em duas gerações: descartar a mais velha é um só passo, com qualquer número de clientes. Sob uma enchente de endereços, os mais antigos são esquecidos e recomeçam a contagem; o limite continua a aplicar-se aos restantes.

## Consequências

- Custa cerca de 23 µs de processador por pedido, medidos em memória com 32 ligações: mais 13 % numa leitura e 10 % numa escrita.
- Atrás de um proxy sem `ONDJANGO_TRUST_FORWARDED_FOR`, todos os clientes anónimos partilham um limite.
- Uma janela fixa deixa passar até ao dobro do limite à volta da mudança de janela, como no Seiva.
- Se a base de dados ficar presa sem responder, a sonda que fez a pergunta fica à espera; as outras recebem `503`. O orquestrador deve ter um prazo na sonda.
- Os 5 segundos de espera também se aplicam em desenvolvimento, onde o Seiva usa 0. Põe a variável a 0 para parar logo.
