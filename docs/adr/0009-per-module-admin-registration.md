# ADR 0009 — Registo de administração por módulo

- Estado: Proposto
- Data: 2026-12-23
- Origem: [ADR 0009 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0009-per-module-admin-registration.md)

## Contexto

Estar no contrato não quer dizer que se deva mostrar a um operador.

## Decisão

Cada módulo declara, na sua `interface`, um valor que diz o que é administrável e com que permissões. A raiz passa a lista à consola. A consola mostra só o que está declarado **e** o chamador pode ver; a guarda da rota continua a ser a autoridade.

## Estado da implementação

Nada construído. Depende do [ADR 0008](0008-admin-console-as-an-extension.md).

## Consequências

Sem registo em tempo de ligação, a lista é explícita na raiz: vê-se num só sítio o que está exposto.
