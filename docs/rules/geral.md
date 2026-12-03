# Geral

## Regras por stack

Antes de implementar, identifique a stack do projeto e leia a rule correspondente:

| Stack | Arquivo |
|---|---|
| PHP / Laravel | `docs/rules/php.md` |
| JavaScript / React | `docs/rules/javascript.md` |

Leia a rule de cada stack em uso no projeto. Em projetos full stack (ex.: Laravel + React), leia as duas. Detalhes de estrutura, imports, HTTP, formatação e convenções de código ficam nas rules específicas.

Se a stack **não** tiver rule nem molde, use mesmo assim a arquitetura dos moldes (Queries, Services, envelope, nomenclatura de arquivos) na medida em que o framework permitir. Não invente pastas ou camadas que o próprio framework rejeita só para espelhar Laravel ou React.

---

## Convenções absolutas (bloqueantes)

Violação = **rejeitar diff** (agente executa `agents/scripts/validar-convencoes-diff.sh` automaticamente; dev não roda manualmente).

| Regra | Onde detalhar |
|---|---|
| Imports PHP/JS com seções `// CATEGORIA` | § Organização de Imports abaixo + rules da stack |
| PHP: `$retorno` antes de `response()->json()` | `docs/rules/php.md` § Controllers JSON |
| Queries principal: só `index/show/store/update/destroy` | `docs/rules/php.md` § Queries |
| Query principal PHP: sem injeção de Query/Service; sem enriquecimento pós-`get` | `docs/rules/php.md` § Queries |
| JSON / View Service: `index`/`show` da entidade via `App\Services\{Entidade}\Service` | `docs/rules/php.md` § Queries |
| Ação específica em subpasta (`Referencia/Queries.*`, método `store`) | `docs/rules/javascript.md` § Queries |
| JS Queries: `const url` + `const options` + `fetch(url, options)` | `docs/rules/javascript.md` § HTTP |

Checklist e moldes: `agents/fragments/gate-convencoes-codigo.md`.

---

## Escopo mínimo

**Obrigatório em todo trabalho** — planejamento, revisão, implementação e entrega.

* Alterar somente o que foi pedido
* Solução mais simples primeiro; em dúvida, perguntar ao dev
* Não modificar código não solicitado
* Não adicionar abstrações, arquivos ou camadas sem necessidade concreta
* Não importar dependências desnecessárias
* Não reescrever arquivos inteiros para mudanças pequenas
* Não adicionar tratamento de erro para cenários impossíveis ou extremamente improváveis
* Não refatorar fora do escopo solicitado
* Não mover arquivos sem motivo claro
* Não criar helpers genéricos prematuramente
* Evitar efeitos colaterais fora do escopo da tarefa

### Antes de executar

* Aplicar `agents/fragments/gate-anti-slop.md` para definir o menor escopo capaz de atender aos requisitos antes de implementar ou redigir

### Antes de entregar

* Confirmar que só alterou o código solicitado
* Verificar se existe abordagem mais simples
* Confirmar que nenhum arquivo não solicitado foi tocado
* Aplicar `agents/fragments/gate-anti-slop.md` (ritual de saída bloqueante) antes de concluir
* Executar `bash {GRIMOIRE}/agents/scripts/validar-convencoes-diff.sh` no repositório alterado; falha bloqueia entrega
* Aplicar `agents/fragments/gate-convencoes-codigo.md` quando o diff incluir PHP ou Queries JS/TS
* Após alterar código, executar a validação mais específica disponível para a mudança. Se não puder executá-la, informar o motivo e não declarar a tarefa concluída sem registrar essa limitação.

### Proteção de alterações do desenvolvedor

**É proibido desfazer, sobrescrever, apagar, restaurar ou descartar alterações que já existiam no worktree ou que surgirem durante a execução.** Elas devem ser tratadas como alterações do desenvolvedor, mesmo que estejam fora do escopo do plano, staged, unstaged ou untracked.

* Antes de planejar, implementar, delegar ou revisar, registrar um baseline com `git status`, os diffs staged/unstaged e um snapshot do conteúdo de arquivos untracked relevantes. Para arquivos sensíveis, ignorados ou de configuração local, registrar apenas path e hash; nunca copiar credenciais ou dados sensíveis.
* Durante a execução, detectar alterações concorrentes antes de iniciar cada tarefa, antes de aplicar correções de subagents e antes da entrega.
* Em arquivo compartilhado, preservar integralmente os trechos concorrentes e integrar apenas a mudança necessária para a tarefa.
* Se preservar uma alteração impedir a implementação, gerar conflito sem resolução inequívoca ou exigir modificar/remover aquele trecho, parar e pedir instrução explícita ao desenvolvedor.
* Nunca usar `git restore`, `git checkout --`, `git reset`, `git clean`, stash, exclusão de arquivo ou reescrita integral para eliminar alterações fora da tarefa.
* Na revisão e na entrega, comparar o estado com o baseline e rejeitar qualquer regressão, remoção ou sobrescrita não autorizada de alteração preexistente ou concorrente.

Essa proteção tem prioridade sobre a regra de manter o escopo mínimo: “fora do escopo” significa **não tocar**, nunca desfazer.

---

## Princípios de Desenvolvimento

* Código idiomático, tipado e legível
* KISS é inegociável
* Preferir soluções simples e previsíveis
* Priorizar reutilização do código existente antes de criar novos componentes
* As melhores práticas gerais só devem ser aplicadas quando não conflitarem
com regras específicas do projeto nem com padrões consolidados no módulo alterado.
Não modernizar, refatorar ou substituir padrões existentes fora do escopo solicitado.

---

## Legibilidade — valores explícitos

* Armazenar o resultado de funções, métodos e construções de objetos em variáveis com nomes claros antes de passá-lo como argumento de outra chamada ou usá-lo como valor de um array/objeto, inclusive em retornos e propriedades JSX. Separar o cálculo do valor de seu uso; não aninhar chamadas nesses pontos.
* Literais e acessos simples a variáveis, propriedades ou índices podem ser usados diretamente.
* Calcular valores dentro do callback, condição ou bloco em que serão usados, preservando o momento da execução, a ordem das operações e os bloqueios existentes. Não antecipar avaliações que antes dependiam de uma condição.

---

## Dúvidas

* Perguntar antes de planejar, implementar ou revisar somente quando a dúvida puder mudar comportamento, escopo, risco ou decisão
* Não interromper o trabalho por detalhes triviais que possam seguir o padrão existente sem alterar o resultado
* Nunca assumir requisitos implícitos quando houver ambiguidade relevante

---

## Nomenclatura

* Funções, métodos e classes em português, salvo instrução contrária
* Ao criar novos arquivos, seguir o padrão já existente no projeto

### Regras de diretório e namespace

* Diretórios e namespaces devem usar substantivo nominizável — nunca verbos no infinitivo ou imperativo

#### Exemplos

* ❌ `/Services/Carro/Andar`
* ❌ `/Services/Carro/Listar`
* ✅ `/Services/Carro/Movimentacao`
* ✅ `/Services/Carro/Listagem`

---

## Services e Queries

Em stacks com rule ou molde, adote o padrão. Para detalhes de implementação, consulte a rule da stack em uso (`docs/rules/php.md` ou `docs/rules/javascript.md`). Sem rule própria, preserve a separação de responsabilidades no idioma do framework, sem criar Services, Queries ou paths que o framework já resolve de outro jeito.

O nome do arquivo deve representar apenas o tipo (Service.* ou Queries.*).

Regras de negócio específicas devem ficar localizadas nos services.

Queries básicas sempre devem ficar em Queries (index/show/store/update/destroy)

Usar subpasta de contexto (ex.: `Finalizacao/Service.php`) é decisão do desenvolvedor. Em dúvida, perguntar ao dev — independente da stack.

### Exemplos

* ❌ `FinalizacaoService.php`
* ✅ `Finalizacao/Service.php`
* ❌ `CancelamentoQueries.tsx`
* ✅ `Cancelamento/Queries.tsx`

O contexto deve estar no namespace/diretório.

### Exemplos

* ✅ `app/Services/Pedido/Finalizacao/Service.php`
* ✅ `resources/js/Queries/Pedido/Cancelamento/Queries.tsx`

---

## Retornos

Queries, Services de negócio e endpoints JSON usam o padrão `sucesso` / `dados` / `erros`, independente da stack. Controllers Inertia e View Services devolvem o contrato da tela ou redirect, conforme a rule da stack.

```txt
{ sucesso, dados, erros }
```

* Sucesso: `{ sucesso: true, dados: {...}, erros: [] }`; leitura de entidade usa objeto/modelo e listagem usa a estrutura de lista e paginação definida pela feature
* Falha: `{ sucesso: false, dados: [], erros: ['...'] }`; em leituras cuja tela depende de uma estrutura fixa, `dados` pode conter o fallback vazio desse contrato (ex.: `lista` e `paginacao`).
* Quando uma operação em lote admitir sucesso parcial, preserve no retorno o identificador de cada item que falhou e a causa da falha. Repasses entre camadas devem manter essa associação até quem consome o resultado.

Detalhes de sintaxe e uso por stack ficam em `docs/rules/php.md` e `docs/rules/javascript.md`. Não inventar outro formato de retorno quando esse padrão se aplicar.

---

## Organização de Imports

Em arquivos novos ou em pasta `Referencia/`, com 3+ imports em PHP ou JavaScript/React, agrupar imports por categoria lógica, cada grupo com comentário de seção em maiúsculas. Nunca misturar categorias no mesmo bloco. Legado tocado incidentalmente não é reformatado só para aplicar esta regra.

```txt
// CATEGORIA
import/use ...
```

* Só criar a seção se existir ao menos um import daquela categoria
* Priorizar o diretório de nível mais baixo ao nomear a seção (ex.: `Eloquent\Builder` → `// ELOQUENT`)
* Manter ordem consistente dentro do arquivo; remover imports não utilizados

Lista de seções e ordem por stack: `docs/rules/php.md` e `docs/rules/javascript.md`. Em dúvida, seguir o padrão do arquivo ou módulo alterado.

---

## Contexto e Docs

* Antes de implementar, analisar `docs/` **local do projeto** para verificar se existe `docs/features/<feature>/specs.md` e se contém informações relevantes à alteração
* Localizar o contexto completo da feature antes de alterar código
* Atualizações relevantes devem refletir no `docs/features/<feature>/specs.md`

### Regras

* Docs do projeto servem como contexto de negócio e arquitetura
* O diretório `docs/` do projeto deve conter specs de features (`docs/features/`), contexto de negócio e, temporariamente, artefatos em `docs/modelagem/` — convenções ficam no **Dev Grimoire** local (clone `dev-grimoire` no pai, ancestral ou pasta irmã do ancestral; ver `docs/rules/global.md`)
* Specs e planos gerados por frameworks devem ser descartados após implementação
* O `specs.md` deve ser 100% informativo, com o único intuito de explicar a feature e decisões (evitar tom de changelog. 100% informativo)

### Geração e atualização de specs

* Specs devem ser sempre simples, humanizadas e diretas, com palavras comuns e apenas as seções necessárias para entender a feature.
* Priorize propósito, comportamento, regras de negócio e decisões relevantes. Inclua detalhes técnicos e referências ao código somente quando ajudarem a esclarecer esses pontos; não transforme a spec em um inventário de métodos, campos ou arquivos.
* O tamanho deve acompanhar a necessidade real da feature. Não copie a extensão ou todas as seções do molde ou de specs existentes, nem repita convenções já documentadas no Grimório.
* Antes de salvar, aplique o gate bloqueante `agents/fragments/gate-anti-slop.md`: remova repetições, jargão, seções vazias e detalhes sem utilidade, preservando as informações necessárias para compreender o comportamento.

---

## Planos

* Planos de implementação devem ser salvos em `docs/modelagem/{feature}/plano/{feature}.md`
* Todo plano, simples ou com modelagem, deve gerar junto um resumo em `docs/modelagem/{feature}/resumo.md`: o que é a feature, como é hoje e como vai ficar (formato em `agents/fragments/escrita-humanizada.md`)
* Artefatos em `docs/modelagem/{feature}/` (modelagem, plano, resumo) são temporários — não documentação permanente do repositório
* Após a feature estar implementada e entregue, excluir por completo os artefatos temporários gerados em `docs/modelagem/{feature}/`; se houver conteúdo preexistente ou de autoria incerta, pedir instrução ao desenvolvedor

---

## Git

### Commits

* Commits em português
* Descrever as alterações com substantivos; não usar verbos no imperativo
* Todos os commits devem seguir o seguinte padrão:
```
{TAREFA}: descrição objetiva e breve
```

`{TAREFA}` é a feature ou entidade em maiúsculas (ex.: `PRODUTOS`, `CARROS`). Não usar prefixo `CHORE:`.

### Exemplos de commit

Correto:

```
PRODUTOS: ajuste de regra de estoque
CARROS: inclusão de filtro por placa
```

Incorreto:

```
CHORE: atualizar dependências
CARROS: adicione filtro por placa
ajustar validação do formulário de produtos
analisar código fonte de variações
```

### Nunca commitar

* `.env`
* credenciais
* tokens
* arquivos de build
* logs

---

## Segurança

* Em sistemas multi-tenant, restrinja leituras e alterações ao tenant autorizado para a operação. Quando houver identificadores internos e externos, use o vínculo definido pelo projeto para localizar o registro no tenant correto.
* Nunca expor credenciais no código
* Variáveis sensíveis sempre em `.env`
* Nunca logar:

  * senhas
  * tokens
  * documentos pessoais
  * dados sensíveis

---

## Regras Gerais

* No prompt temos .env para variáveis sensíveis, mas cada projeto/stack pode ter um arquivo diferente, isso deve ser levado em consideração.
