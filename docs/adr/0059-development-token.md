# ADR 0059 — Token de desenvolvimento

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0059 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0059-development-token.md)

## Contexto

Um projecto novo responde `401` a tudo, e a saída fácil é tirar a guarda ou escrever um token no código. O `shop_api` tinha a segunda: `shop-token` estava em `shop.az`, e quem lesse o repositório entrava em qualquer cópia do serviço.

## Decisão

- **O serviço não traz tokens.** Quem pode chamar vem em `ONDJANGO_TOKENS`: JSON com o SHA-256 de cada token, o sujeito, o inquilino e as permissões. Sem a variável, ninguém entra, e o arranque avisa.
- **Um valor errado impede o arranque.** A mensagem diz qual é a entrada, e nunca o que lá está, porque pode ser um token posto por engano no lugar do SHA-256.
- **`./dev.sh start`** gera um token para esta cópia do código, guarda-o em `.dev/token`, fora do git e com acesso só do dono, e arranca o serviço com o SHA-256 dele. As permissões são todas as que as rotas pedem, lidas do contrato.
- **`./dev.sh token`** escreve o token e mais nada, para caber em `$(...)`.
- **O serviço não tem modo de desenvolvimento.** Recebe a mesma variável que numa instalação a sério.
- **Se `ONDJANGO_TOKENS` já existir, manda ela, inteira:** o `start` não acrescenta nada e o `token` recusa.

## Estado da implementação

Construído em `ondjango_http.credentials`, `dev.sh` e `apps/shop_api/src/dev_credentials.az`. O `dev_e2e.py`, que o `check.sh` corre, arranca o serviço pelo `dev.sh` e confirma que só entra o token desta cópia.

Diferenças para o Seiva:

- Lá o token é um JWT assinado com uma chave ES256, dura 8 horas e aceita escolher as permissões. Aqui é um valor aleatório de 32 bytes que não caduca, porque a Ayize 0.54.0 não tem assinaturas assimétricas ([ADR 0006](0006-identity-and-authentication.md)). Para o trocar, apaga-se `.dev/token` e reinicia-se o serviço.
- Lá são comandos da CLI. Aqui é um script, porque não há CLI e a Ayize não deixa criar um ficheiro só para o dono.

## Consequências

- **O `shop-token` continua nos testes, na paridade e no banco de medições**, em `apps/shop_api/test_tokens.json`. O exemplo em Rust tem-no escrito no código, e a paridade precisa de que seja igual. Só entra num serviço a quem alguém dê esse ficheiro.
- `ayize run` sozinho responde `401` às rotas guardadas. Era `200` com `shop-token`.
- O mapa de tokens de `ondjango_http.app` passou a ter `(sujeito, inquilino, permissões)` em vez de um `Principal`: uma `struct` não atravessa para a tarefa de cada ligação.
