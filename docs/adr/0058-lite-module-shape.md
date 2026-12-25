# ADR 0058 — Módulo num só pacote

- Estado: Aceite, construído
- Data: 2026-12-23
- Origem: [ADR 0058 do Seiva](https://github.com/ngolacloud/seiva/blob/main/docs/adr/0058-lite-module-shape.md)

## Contexto

Cinco pacotes para um módulo pequeno é muita cerimónia.

## Decisão

- Um módulo pode ser **um pacote com seis ficheiros**: `<módulo>_<camada>.az` para cada uma das cinco camadas, e `<módulo>.az`, a entrada. Os cinco pacotes continuam a ser a forma por omissão.
- **Os nomes são os mesmos nas duas formas.** `import bookmarks_domain` encontra o ficheiro ao lado ou o pacote com esse nome. Por isso a regra de camadas é uma só, e um módulo que cresça passa a cinco pacotes sem mudar uma linha das camadas.
- A entrada é o único ficheiro que os outros pacotes conseguem importar. Só pode importar a facade, a infra-estrutura e a interface do próprio módulo.
- As cinco camadas são obrigatórias, e **não há mais ficheiros**: um `util.az` seria código que nenhuma regra lê.
- O `lint.az` só aceita `import nome`, sozinho na linha. A Ayize aceita outras formas (`as`, ou depois de um `;`) que esconderiam um import da regra.

## Estado da implementação

Construído no `lint.az`. O exemplo é `examples/bookmarks`, o mesmo do Seiva, com testes em `apps/bookmarks_demo`. O `check.sh` compila esse programa com `ayize build` e corre o executável, porque foi aí que a Ayize 0.53.0 falhava.

Provado numa cópia: separado em cinco pacotes, com os ficheiros das camadas iguais byte a byte, o módulo passa o lint e os testes.

## Consequências

- Na forma de um pacote, é só o lint que impede uma camada de chamar outra. Na de cinco, também: a Ayize resolve qualquer pacote que a aplicação declare.
- `ayize check` lê só o ficheiro de entrada, por isso o `check.sh` verifica os ficheiros um a um.
- Passar de uma forma à outra faz-se à mão: criar os `Ayize.toml` e mudar quem compõe a aplicação. O Seiva tem um comando para isso; aqui não há CLI.
- Os ids vão em texto, como nos módulos da loja. No `bookmarks` do Seiva são números.
