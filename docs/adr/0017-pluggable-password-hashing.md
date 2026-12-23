# ADR 0017 — Hash de palavras-passe

- Estado: Bloqueado pela Ayize
- Data: 2026-12-23
- Origem: [ADR 0017 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0017-pluggable-password-hashing.md)

## Contexto

Guardar palavras-passe exige Argon2id ou equivalente, e poder trocar de algoritmo sem invalidar as que existem.

## Decisão

O desenho é o do Seiva: uma lista ordenada de algoritmos, o primeiro para as novas, e novo hash no login quando o guardado for antigo. **Não se usa SHA-256 nem HMAC iterado como substituto.**

## Estado da implementação

Bloqueado: a stdlib da Ayize 0.53.0 não tem Argon2, scrypt nem bcrypt.

## Consequências

Até lá, o Ondjango não guarda palavras-passe. O login fica num fornecedor de identidade.
