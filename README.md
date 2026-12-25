# Ondjango

A framework do Seiva escrita em [Ayize](https://github.com/angolardevops/ayize). Tem nome
próprio para não se confundir com o **Delonix Seiva**, que é o projecto em Rust: são dois
produtos com o mesmo desenho. *Ondjango*, em umbundu, é a casa redonda onde a comunidade se
reúne para conversar e decidir.

Serve duas coisas: ter este desenho em Ayize, e **medir se a Ayize está ao nível do Rust, do
Go e do Python** num serviço backend real, não em exemplos.

O contrato HTTP é o mesmo do Seiva. Por isso os tipos de erro continuam `urn:seiva:*` e a
extensão OpenAPI `x-seiva-requires`: um cliente do Seiva funciona sem mudar nada.

O juiz é o Seiva em Rust: os dois serviços recebem os mesmos pedidos e têm de responder o
mesmo.

> **Ainda não serve para produção.** Não valida JWT, só tokens fixos,
> dados na configuração ([ADR 0006](docs/adr/0006-identity-and-authentication.md)). O `shop_api` é
> um exemplo: não o exponhas na rede.

As decisões estão em [`docs/adr`](docs/adr/README.md): uma por cada ADR do Seiva, mais as próprias.

## Versões

São três produtos, cada um com o seu número. Não têm de coincidir.

| Produto | Versão |
|---|---|
| Ondjango | 0.1.0 |
| Seiva (Rust) | 0.5.1 |
| Ayize (linguagem) | 0.54.0 |

O Ondjango segue **uma** versão do Seiva e **uma** da Ayize, escritas em `versions.env`. O
`check.sh` falha se algum ficheiro, o serviço ou a Ayize instalada disser outra coisa.

## Veredicto (2026-12-25, Ayize 0.54.0)

| Pergunta | Resposta |
|---|---|
| Consegue exprimir a arquitectura do Seiva? | **Sim.** Cinco camadas, contrato único, outbox, coreografia por eventos |
| Dá as mesmas respostas que o Rust? | **Quase.** 44 de 53 verificações idênticas, incluindo o `openapi.json` (só mudam o nome e a versão do serviço); 9 diferenças, todas declaradas |
| É correcta sob concorrência? | **Sim, no que se mediu.** 50 clientes, 300 unidades: exactamente 300 reservas e uma encomenda por chave, também com 8 núcleos |
| Tem o desempenho do Rust e do Go? | **Não.** Nas rotas com lógica, 4 a 9 vezes menos pedidos/s, e 1,5 a 4 vezes com `AYIZE_PROCS=8` |
| Tem o desempenho do Python? | **Por omissão não**: 0,3 a 0,9 vezes o Python. Com `AYIZE_PROCS=8`, 0,5 a 2,4 vezes, conforme a rota e a ronda |
| Está pronta para produção? | **Ainda não.** As três lacunas da Ayize que bloqueavam estão corrigidas na 0.54.0. Falta validar JWT, que espera por RS256 e ES256 na Ayize |

## O que está portado

| Pacote | Equivalente em Rust |
|---|---|
| `pkgs/ondjango_contract` | `seiva-contract`, `#[seiva::facade]`, `WireSchema`, `DomainEvent` |
| `pkgs/ondjango_http` | `seiva-http` e `#[seiva::controller]`: autenticação, permissões, validação, RFC 9457, cabeçalhos de segurança |
| `pkgs/ondjango_openapi` | `seiva-openapi` |
| `pkgs/ondjango_store` | `seiva-ports` e `seiva-events`: unidade de trabalho, outbox, inbox, relay, dead letters |
| `pkgs/ondjango_edge` | de `seiva-http` e `seiva-server`: limitador de taxa, prontidão e paragem |
| `pkgs/ondjango_metrics` | `seiva-observability`: `/metrics` em formato Prometheus |
| `pkgs/ondjango_postgres` | `seiva-data-sqlx`: o mesmo store sobre PostgreSQL; e o limite de pedidos partilhado entre réplicas (`seiva-ratelimit-redis`) |
| `shop/inventory_*`, `shop/orders_*` | `examples/shop/{inventory,orders}`, um pacote por camada |
| `apps/shop_api` | `apps/shop-api`, com o relay ligado |
| `examples/bookmarks` | `examples/bookmarks`: um módulo inteiro num só pacote |
| `apps/bookmarks_demo` | os testes desse módulo, e um executável feito com `ayize build` |
| `lint.az` | as regras do `seiva lint` sobre as camadas e o âmbito global, escritas em Ayize |
| `adr.az` | confirma que o índice das decisões diz o mesmo que os ficheiros |
| `versions.az` | confirma que todas as versões são as de `versions.env` |

**Não portado:** `/docs` e consola de administração, gRPC, envio de
traces, CLI, os módulos `catalog`, `payments` e `notifications`, e os restantes crates.

## Correr

Precisa da [Ayize 0.54.0](https://github.com/angolardevops/ayize/releases/tag/v0.54.0).

```sh
./dev.sh start      # http://127.0.0.1:8090
curl -H "Authorization: Bearer $(./dev.sh token)" http://127.0.0.1:8090/v1/orders   # noutro terminal
```

O token é gerado no primeiro uso e é só desta cópia do código. Fora do teu computador, quem pode
chamar vem em `ONDJANGO_TOKENS` ([ADR 0059](docs/adr/0059-development-token.md)); sem ela, todas as
rotas guardadas respondem `401`.

Assim, os dados ficam em memória. Para os guardar em PostgreSQL, aplica as migrações uma vez e
indica a base de dados:

```sh
export DATABASE_URL=postgres://user:password@localhost:5432/shop
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -1 \
  -f pkgs/ondjango_postgres/migrations/0001_store.sql \
  -f pkgs/ondjango_postgres/migrations/0002_rate_limits.sql \
  -f pkgs/ondjango_postgres/migrations/0003_event_trace.sql
./dev.sh start
```

Todos os portões:

```sh
./check.sh
```

Com a paridade, que precisa do serviço em Rust:

```sh
git clone https://github.com/ngolacloud/seiva ../seiva
. ./versions.env
(cd ../seiva && git checkout "$SEIVA_REF" && cargo build --release -p shop-api)
RUST=../seiva/target/release/shop-api ./check.sh
```

Com o PostgreSQL, que precisa do `psql` e de uma base de dados que os testes **esvaziam**:

```sh
TEST_DATABASE_URL=postgres://user@localhost/ondjango_test ./check.sh
```

Sem `RUST` ou sem `TEST_DATABASE_URL`, o `check.sh` corre o resto e diz o que saltou. As diferenças aceites
estão em `parity/known.json`, cada uma com a razão. Uma diferença nova falha, e uma que
deixe de existir também, para a lista não envelhecer.

## Desenho: onde difere do Rust, e porquê

- **O estado vive numa só tarefa.** O `http.serve` dá a cada ligação uma tarefa com
  ambiente próprio, e pelos canais só passam dados. O store é dono do estado e não corre
  código dos módulos: um erro ali derrubaria o serviço. Um erro num caso de uso dá 500
  só a esse pedido.
- **A transacção é optimista.** Junta escritas e eventos e envia-os numa só mensagem, com
  a revisão de cada linha lida. O dono aplica tudo ou nada; em conflito, repete-se. Não há
  trinco que fique preso se a tarefa morrer.
- **Idempotência e inbox na mesma transacção que os dados.** Uma repetição não tem um
  segundo efeito.
- **O contrato é um valor.** Sem macros, o descritor escreve-se à mão. O serviço recusa
  arrancar se faltar ou sobrar um handler. Em Rust, isto é erro de compilação.

## Desempenho

Medido em 2026-12-25 com a Ayize 0.54.0 publicada. Apple M5 Pro, 32 ligações keep-alive, 2 s por
medição, um servidor de cada vez, com o gerador de carga na mesma máquina. Pedidos por
segundo, primeira e segunda ronda:

| Servidor | `health` | `available` (leitura) | `reserve` (escrita) | Memória no fim |
|---|---|---|---|---|
| Rust (Seiva) | 54 mil · 28 mil | 29 mil · 42 mil | 33 mil · 50 mil | 7 · 7 MB |
| Go (`net/http`) | 59 mil · 35 mil | 28 mil · 37 mil | 46 mil · 43 mil | 25 · 25 MB |
| Python (stdlib, threads) | 14 mil · 13 mil | 8 mil · 17 mil | 21 mil · 19 mil | 30 · 30 MB |
| Ayize 0.54.0 | 16 mil · 15 mil | 7,4 mil · 6,6 mil | 5,3 mil · 5,5 mil | 426 · 424 MB |
| Ayize 0.54.0, `AYIZE_PROCS=8` | 31 mil · 29 mil | 19 mil · 15 mil | 11 mil · 13 mil | 604 · 599 MB |

Como ler:

- **São ordens de grandeza.** A máquina tinha outra carga (média de 4 a 17) e estava a
  bateria; as rondas variam até 2 vezes.
- **O gerador pode ser o tecto do Rust e do Go.** A distância real pode ser maior.
- **O Python é a stdlib com threads**, não FastAPI com uvicorn.
- **O servidor da Ayize não é o problema.** O custo está em interpretar o código do
  framework.
- **A memória é alta, mas estabiliza.** Com leituras seguidas, ficou nos 399 MB ao fim de 9 s e aí
  se manteve até aos 21 s.
- **`{"workers": N}` do `http.serve` não serve aqui**: dentro do handler não há canais, e é por um
  canal que se chega ao store.
- **O AOT não foi medido.**

Repetir: `RUST=<shop-api sem limitador de taxa> bench/run.sh`.

## Lacunas da Ayize, por prioridade

Todas confirmadas a correr código. As marcadas com ● foram repetidas na 0.54.0.

### Corrigidas na 0.54.0

1. ● **Closures num handler faziam a memória crescer sem parar** (angolardevops/ayize#559). Agora
   estabiliza. Reprodução em `gaps/closure_cycle_leak.az`.
2. ● **Um erro não se continha sem perder a tarefa** (angolardevops/ayize#562). `task.guard`
   contém-no, e é o que protege a entrega de eventos ([ADR 0106](docs/adr/0106-contain-subscriber-errors.md)).
3. ● **`ayize build` esquecia ficheiros** (angolardevops/ayize#566). O `shop_api` construído
   responde, e dois pacotes com um ficheiro do mesmo nome usam cada um o seu.

### Obrigam a contornar no desenho de bibliotecas

4. ● **`spawn` e `http.serve` só vêem funções do programa principal** (`E0575`, `E0531`).
   Um framework não pode ser dono do ciclo do servidor: cada aplicação repete três
   funções em `main.az`.
5. ● **Os tipos não atravessam módulos.** `x: mod.Tipo` e `mod.Tipo { … }` não são aceites
   (`impl mod.Contrato for T` e `mod.Variante(…)` vistos só na 0.53.0). Perdem-se as
   anotações onde mais interessam, nas fronteiras.
6. ● **`ayize check` só analisa um ficheiro**, também dentro do mesmo pacote. Um nome inexistente num módulo importado, ou
   uma função que a stdlib não tem (`fs.nope`), só aparece a correr.
7. ● **`ayize test` não resolve dependências transitivas** a partir do `Ayize.toml`, ao
   contrário do `ayize run`. O `check.sh` contorna-o com `ayize update` em cada pacote.
8. **Sem macros, e `reflect` não dá os tipos dos campos.** Não se consegue derivar o
   esquema de um DTO; escreve-se à mão.

### Correcção e segurança

9. ● **`reflect("integer").name` devolve `"integer"`**: para uma string, dá o valor e não o
   tipo. Um descodificador que confie nisto aceita texto como número. Aqui usa-se
   `v == str(v)`, com teste.
10. ● **`json.parse` aceita chaves repetidas** e fica com a última. O Rust recusa.
11. **Sem inteiros acima de 64 bits com sinal.** Os ids de 128 bits andam em texto, e uma
    quantidade acima de `i64::MAX` é recusada.
12. **O 500 do `http.serve` é texto fixo**, sem gancho para RFC 9457, e um corpo vazio leva
    sempre `Content-Type`.

### Ergonomia e documentação

13. ● **O traceback culpa o ficheiro errado:** um erro num módulo importado aparece com o
    nome e o texto do programa principal.
14. **`list` é palavra reservada** e não pode dar nome a um método; o erro não o diz.
15. **`<` não funciona entre strings**, embora `sort()` as ordene.
16. ● **Uma função num campo não se chama directamente:** `(s.f)(x)` dá `E0542`.
17. **A documentação diverge do código:** `uuid.v7` e `json.to_string` dizem devolver
    `Result` e devolvem string.
18. ● **`[1, 2].any(f)` ignora a função e devolve `false`**, sem erro: o `any` de uma lista só olha
    para os seus valores. Aqui usa-se `filter`.

## O que a Ayize já faz bem

- `http.serve` rápido, com isolamento de erros por pedido e paragem limpa por sinal.
- Canais baratos: cerca de 5 µs por ida e volta entre tarefas.
- Contratos estruturais, `Result` com `?`, e erros com código e causa.
- Um binário único de 13 MB, que arranca em cerca de 50 ms.
- `check`, `fmt`, `lint` e `test` incluídos, sem instalar mais nada.

## A seguir

A ordem e as razões estão no [índice das decisões](docs/adr/README.md#por-onde-começar). Em paralelo:
medir com o AOT, e repetir o `bench/run.sh` quando sair a versão da Ayize com o motor de bytecode.

## Licença

[Apache-2.0](LICENSE-APACHE) ou [MIT](LICENSE-MIT), à escolha.
