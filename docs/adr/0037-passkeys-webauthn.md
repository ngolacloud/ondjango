# ADR 0037 — Passkeys

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0037 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0037-passkeys-webauthn.md)

## Contexto

As passkeys resistem a phishing porque a chave está presa ao domínio.

## Decisão

O desenho é o do Seiva: desafio de uso único no servidor, verificação da origem e do contador de assinaturas.

## Estado da implementação

Bloqueado: precisa de verificar assinaturas ES256 e de ler CBOR. A stdlib não tem nenhum dos dois.

## Consequências

Fica no fornecedor de identidade. **Não se escreve verificação de assinaturas em Ayize.**
