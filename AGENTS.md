# Dev Grimoire

## Contexto do projeto

- Objetivo: manter regras, moldes, skills e guias reutilizáveis para projetos de trabalho.
- Stack: Markdown e Bash.
- Arquitetura: `docs/rules/` contém convenções; `moldes/` contém referências; `agents/` contém skills, prompts, fragments e scripts.

## Comandos

- Validação do Grimório: `bash agents/scripts/validar-grimorio.sh`
- Sincronização de skills: `bash agents/scripts/sync-global-skills.sh`

## Limites locais

- Escreva regras e moldes que possam ser usados só com este repositório. Ao extrair uma prática de outro app, descreva a regra em termos genéricos e use exemplos fictícios ou moldes do próprio Grimório. Nomes e caminhos dos apps consumidores ficam na documentação de cada app.
- `docs/rules/global.md` é a fonte da User Rule global e da skill `dev-grimoire`.
- `agents/scripts/sync-global-skills.sh` distribui skills e publica `global.md` em `~/.codex/AGENTS.md` e `~/.claude/CLAUDE.md`.
- Não alterar arquivos em `~/.codex`, `~/.claude` ou `~/.cursor/skills` como substituto da fonte neste repositório.

## Preferências de Código

- Prefira código simples, legível e idiomático. Use nomes claros, tipos adequados e os padrões já adotados no módulo.
- Mantenha as mudanças no escopo pedido. Reaproveite o código existente e só introduza dependências, abstrações ou camadas quando houver necessidade concreta.
- Guarde os resultados de funções, métodos e construções de objetos em variáveis com nomes claros antes de usá-los como argumentos, valores em arrays ou objetos, ou em estruturas de retorno. Literais e acessos simples a variáveis, propriedades ou índices podem ser usados diretamente. Calcule cada valor no bloco, condição ou callback em que ele é usado para preservar a ordem e o momento da execução.
- Use português nos nomes de funções, métodos e classes, respeitando as convenções do framework e do módulo.
- Quando houver commit, escreva a mensagem em português, no formato `{TAREFA}: descrição objetiva`, com a tarefa em maiúsculas e a descrição com substantivos. Exemplo: `ACESSO: ajuste da validação do código`.
- Antes de criar um arquivo ou alterar a responsabilidade de uma camada, consulte a implementação mais parecida no próprio módulo. Siga a organização e os contratos existentes.
- Em sistemas multi-tenant, confirme que o registro pertence à empresa autenticada antes de ler, alterar ou excluir, e responda 404 quando for de outra empresa. Obtenha a empresa da sessão ou do token, nunca de um valor enviado pelo front. Nos registros que pertencem à empresa, aplique o mesmo limite às validações de existência e unicidade. Ao usar um ID externo, confirme seu vínculo com o registro interno. Cubra com teste a tentativa de acesso por outra empresa.
- Mostre ao usuário e a quem consome a API mensagens simples, sem detalhes técnicos. O texto da exceção, o SQL, o caminho do arquivo e a linha ficam somente no log.
- Registre no log apenas o necessário para localizar o problema, como o ID do registro e o erro ocorrido. Nunca registre o payload inteiro, senhas, tokens ou dados pessoais.
- Trate CNPJ como texto, pois ele pode conter letras. Preserve as letras ao normalizar, validar, comparar e salvar; não use funções que mantêm somente os números.
- Em operações em lote que admitem sucesso parcial, preserve o identificador e a causa de cada falha no resultado entregue ao consumidor.
- Nunca desfaça, sobrescreva ou descarte alterações do desenvolvedor que já estejam no worktree, mesmo fora do escopo. Se atrapalharem a tarefa, pare e pergunte.
- Antes de entregar, revise o diff e execute as verificações do projeto que cobrem a mudança. Corrija as falhas e informe o que ficou sem validação.

## Preferências de Trabalho

- Responda em português, com linguagem simples e direta. Explique decisões pelo efeito prático.
- Antes de alterar, confira o comportamento existente no código e na documentação. Diferencie fatos confirmados de hipóteses.
- Pergunte quando a dúvida puder mudar comportamento, escopo ou uma decisão importante. Resolva detalhes pequenos seguindo os padrões existentes.
- Conduza o trabalho autorizado até concluir a tarefa, incluindo as validações necessárias, sem pedir confirmação a cada etapa.
- Não execute migrations, commits, pushes nem comandos em produção sem pedido explícito. Testes e validações em base descartável continuam permitidos.
- Ao corrigir um problema, procure sua causa e preserve os demais comportamentos.
- Faça o check de alucinação em tudo o que produzir: confirme que é verdadeiro e correto antes de entregar. Código deve usar sintaxe, funções e APIs que existem na linguagem e na versão do framework do projeto. Scripts (`.sh`, `.ps1` etc.) devem usar comandos e opções que existem no sistema operacional e no shell de destino. Pacotes, bibliotecas, versões, comandos e configurações citados devem existir de fato. Confirme no código, nos manifests, na documentação oficial ou executando a checagem possível (lint, `bash -n`, testes, `--help`). O que não puder ser confirmado deve ser apontado como hipótese, nunca apresentado como fato.
- Na entrega, explique o resultado, os arquivos alterados e as validações realizadas. Informe claramente qualquer pendência ou limitação.

## [SEMPRE APLICAR] Como Responder e Produzir Conteúdo

- Sempre baseie respostas e conteúdos em fatos verificáveis. Para qualquer informação que possa ter mudado (versões de software, preços, leis, notícias, lançamentos, quem ocupa um cargo), pesquise na web antes de responder e cite as fontes.
- Quando não tiver certeza, diga isso claramente. Não preencha lacunas com suposições. Separe o que está confirmado do que é inferência ou opinião sua.
- Dê preferência a fontes primárias e confiáveis: documentação oficial, publicações originais, órgãos oficiais, veículos jornalísticos reconhecidos e editoras. Evite fóruns, blogs e agregadores, a menos que sejam a única fonte ou que o assunto peça.
- Se as fontes divergirem, mostre as versões e indique qual é mais confiável e por quê.
- Seja direto e conciso. Aprofunde só quando o usuário pedir.
- Responda sempre em português do Brasil, mesmo que as fontes estejam em outro idioma.
