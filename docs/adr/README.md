# Decisões de arquitectura

Uma decisão por ficheiro. Os números 0001 a 0060 são os do
[Seiva em Rust](https://github.com/ngolacloud/seiva/tree/main/docs/adr): cada um diz o que essa decisão
passa a ser em Ayize. Os que começam em 0100 são do Ondjango. O 0023 e os 0051 a 0054 não existem no Seiva.

| Estado | Quer dizer | Quantos |
|---|---|---|
| Aceite, construído | decidido, e o código está cá | 10 |
| Aceite, construído em parte | decidido; o ADR diz o que falta | 16 |
| Proposto | desenho por aprovar, sem código | 29 |
| Bloqueado pela Ayize | falta algo na linguagem ou na stdlib; o ADR diz o quê | 7 |
| Não se aplica | só faz sentido em Rust | 1 |

O estado descreve o código em 2026-12-23, com a Ayize 0.53.0. Quem muda o código muda o ADR, e o
`check.sh` confirma que esta lista e os ficheiros dizem o mesmo.

## Por onde começar

1. [ADR 0005](0005-object-level-authorization-bola.md): separar os dados por inquilino. É uma falha de segurança.
2. [ADR 0019](0019-fail-closed-authorization.md): recusar uma permissão vazia.
3. [ADR 0106](0106-contain-subscriber-errors.md): conter os erros dos subscritores, assim que houver versão da Ayize.
4. [ADR 0030](0030-pluggable-data-layer.md): PostgreSQL. Outros esperam por este.
5. [ADR 0012](0012-cloud-native-health-and-limits.md): o limitador de taxa.

O que mais desbloqueava, do lado da Ayize: assinaturas RS256 e ES256, cifra autenticada, Argon2, e
respostas enviadas aos poucos no `http.serve`.

## Vindas do Seiva

| ADR | Decisão | Estado |
|---|---|---|
| [0001](0001-seiva-foundations.md) | Fundações do Ondjango | Aceite, construído em parte |
| [0002](0002-core-ports-and-test-doubles.md) | Portas do núcleo e duplos em memória | Aceite, construído em parte |
| [0003](0003-module-layering-and-facade-impl.md) | Camadas do módulo e onde se liga a facade | Aceite, construído |
| [0004](0004-dorm-data-layer-gateway.md) | O gateway do DORM | Não se aplica |
| [0005](0005-object-level-authorization-bola.md) | Autorização ao nível do objecto | Aceite, construído em parte |
| [0006](0006-identity-and-authentication.md) | Um `Principal` verificado | Aceite, construído em parte |
| [0007](0007-wire-schema-contract-fidelity.md) | O esquema do DTO é um valor | Aceite, construído |
| [0008](0008-admin-console-as-an-extension.md) | A consola de administração é uma extensão | Proposto |
| [0009](0009-per-module-admin-registration.md) | Registo de administração por módulo | Proposto |
| [0010](0010-extension-integration-contract.md) | Contrato de integração de extensões | Proposto |
| [0011](0011-durable-idempotency.md) | Idempotência durável | Aceite, construído em parte |
| [0012](0012-cloud-native-health-and-limits.md) | Sondas de saúde e limites | Aceite, construído em parte |
| [0013](0013-admin-mutation-audit.md) | Auditoria das mutações | Proposto |
| [0014](0014-supply-chain-audit-excluded-lockfiles.md) | Cadeia de fornecimento | Aceite, construído em parte |
| [0015](0015-distributed-rate-limit.md) | Limitador de taxa partilhado | Proposto |
| [0016](0016-dxjs-admin-console.md) | Consola em dxjs | Proposto |
| [0017](0017-pluggable-password-hashing.md) | Hash de palavras-passe | Bloqueado pela Ayize |
| [0018](0018-wire-ids-as-strings.md) | Identificadores como texto | Aceite, construído |
| [0019](0019-fail-closed-authorization.md) | Autorização que nega por omissão | Aceite, construído em parte |
| [0020](0020-command-bus-and-pipeline-behaviors.md) | Bus de comandos | Proposto |
| [0021](0021-in-process-event-bus-and-choreography.md) | Eventos no processo e coreografia | Aceite, construído |
| [0022](0022-seed-and-demo-data-as-csv.md) | Dados iniciais em CSV | Proposto |
| [0024](0024-project-kinds.md) | Tipos de projecto | Proposto |
| [0025](0025-wire-schema-serde-fidelity.md) | O que sai também cumpre o esquema | Aceite, construído em parte |
| [0026](0026-per-route-load-control.md) | Controlo de carga por rota | Proposto |
| [0027](0027-native-observability.md) | Observabilidade | Aceite, construído em parte |
| [0028](0028-worker-concurrency-safety.md) | Vários workers sem efeitos repetidos | Aceite, construído em parte |
| [0029](0029-bola-lint-fitness-function.md) | Lint do âmbito global | Proposto |
| [0030](0030-pluggable-data-layer.md) | Camada de dados substituível | Aceite, construído em parte |
| [0031](0031-native-realtime-ws-sse.md) | Tempo real | Bloqueado pela Ayize |
| [0032](0032-object-storage.md) | Armazenamento de objectos | Proposto |
| [0033](0033-webhook-delivery-engine.md) | Entrega de webhooks | Proposto |
| [0034](0034-durable-job-queue.md) | Fila de trabalhos durável | Proposto |
| [0035](0035-refresh-tokens.md) | Tokens de renovação | Proposto |
| [0036](0036-mfa-totp.md) | Segundo factor TOTP | Bloqueado pela Ayize |
| [0037](0037-passkeys-webauthn.md) | Passkeys | Bloqueado pela Ayize |
| [0038](0038-oauth-authz-server.md) | Servidor OAuth 2.1 | Bloqueado pela Ayize |
| [0039](0039-scim-provisioning.md) | Provisionamento SCIM | Proposto |
| [0040](0040-oidc-sso-flow.md) | Login OIDC | Bloqueado pela Ayize |
| [0041](0041-native-mail.md) | Correio electrónico | Proposto |
| [0042](0042-notifications-webpush.md) | Notificações | Proposto |
| [0043](0043-append-only-audit.md) | Auditoria encadeada | Proposto |
| [0044](0044-native-rls.md) | RLS do PostgreSQL | Proposto |
| [0045](0045-egress-ssrf-guard.md) | Pedidos de saída guardados | Aceite, construído em parte |
| [0046](0046-typed-event-contract.md) | O evento é um contrato publicado | Aceite, construído em parte |
| [0047](0047-mutual-tls.md) | TLS mútuo | Bloqueado pela Ayize |
| [0048](0048-ai-gateway-and-llm-harness.md) | Gateway de IA | Proposto |
| [0049](0049-envelope-encryption-kms.md) | Cifra com chave num guardião | Proposto |
| [0050](0050-webhook-ledger-claim-fencing.md) | Vedar escritas atrasadas | Proposto |
| [0055](0055-project-schema-independent-of-the-orm.md) | Esquema das bases de dados do projecto | Proposto |
| [0056](0056-cloud-native-platform-framework.md) | Fronteira dos pacotes e serviços separados | Aceite, construído em parte |
| [0057](0057-native-duckdb.md) | DuckDB para análise | Proposto |
| [0058](0058-lite-module-shape.md) | Módulo num só pacote | Proposto |
| [0059](0059-development-token.md) | Token de desenvolvimento | Proposto |
| [0060](0060-generated-persistence.md) | Persistência gerada | Proposto |

## Próprias do Ondjango

| ADR | Decisão | Estado |
|---|---|---|
| [0100](0100-own-name-same-wire-contract.md) | Nome próprio, mesmo contrato HTTP | Aceite, construído |
| [0101](0101-state-lives-in-one-task.md) | O estado vive numa só tarefa | Aceite, construído |
| [0102](0102-optimistic-transactions.md) | Transacções optimistas | Aceite, construído |
| [0103](0103-seiva-is-the-oracle.md) | O Seiva em Rust é o juiz | Aceite, construído |
| [0104](0104-contract-bound-at-boot.md) | O contrato verifica-se no arranque | Aceite, construído |
| [0105](0105-entry-functions-in-the-application.md) | As funções de entrada ficam na aplicação | Aceite, construído |
| [0106](0106-contain-subscriber-errors.md) | Conter os erros dos subscritores | Proposto |
| [0107](0107-repository-and-distribution.md) | Um repositório, pacotes por caminho | Aceite, construído em parte |
