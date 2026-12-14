#!/usr/bin/env bash
# Valida invariantes objetivos de skills, regras e moldes antes de distribuí-los.
set -euo pipefail

script_dir="$(cd "$(dirname "$0")" && pwd)"
repo_root="$(cd "${script_dir}/../.." && pwd)"

falhar() {
  printf 'grimório inválido: %s\n' "$1" >&2
  exit 1
}

exigir_arquivo() {
  local path="$1"
  [[ -f "${repo_root}/${path}" ]] || falhar "arquivo obrigatório ausente: ${path}"
}

for path in \
  'AGENTS.md' \
  'CLAUDE.md' \
  'docs/rules/global.md' \
  'docs/rules/geral.md' \
  'docs/rules/php.md' \
  'docs/rules/javascript.md' \
  'agents/fragments/gate-anti-slop.md' \
  'agents/fragments/gate-convencoes-codigo.md' \
  'agents/fragments/escrita-humanizada.md' \
  'agents/scripts/validar-convencoes-diff.sh' \
  'agents/scripts/verificar-instalacao-grimorio.sh' \
  'agents/scripts/inicializar-contexto-agentes.sh' \
  'agents/scripts/sync-preferencias-codigo.sh' \
  'agents/skills/check-slop.md' \
  'agents/skills/executar-plano.md' \
  'agents/scripts/validar-checkpoint.sh' \
  'agents/scripts/validar-handoff.sh' \
  'agents/scripts/fixtures/handoff-valido.md' \
  'moldes/contratos/carro.md' \
  'moldes/contratos/fabricante.md' \
  'moldes/agents/AGENTS.md' \
  'moldes/agents/CLAUDE.md' \
  'moldes/laravel/app/Models/Fabricante.php' \
  'moldes/laravel/app/Models/Carro.php' \
  'moldes/laravel/app/Queries/Carro/Queries.php' \
  'moldes/laravel/app/Services/Carro/Service.php' \
  'moldes/laravel/app/helpers.php' \
  'moldes/laravel/app/Helpers/LogHelper.php' \
  'moldes/laravel/app/Helpers/Paginacao.php' \
  'moldes/laravel/app/Http/Controllers/Web/Admin/Carro/CarroController.php' \
  'moldes/laravel/app/Http/Controllers/Web/Admin/Carro/Referencia/CarroReferenciaController.php' \
  'moldes/laravel/resources/js/Queries/Carro/Referencia/Queries.js' \
  'moldes/react/Pages/Carro/Index.tsx' \
  'moldes/react/Pages/Carro/Create.tsx' \
  'moldes/react/Pages/Carro/Edit.tsx' \
  'moldes/react/Components/Forms/Carro/Form.tsx' \
  'moldes/react/Queries/Queries.tsx' \
  'moldes/react/Queries/Carro/Referencia/Queries.tsx' \
  'moldes/react/Services/Service.tsx' \
  'moldes/react/types/carro.ts' \
  'moldes/react/types/fabricante.ts' \
  'moldes/react/types/paginacao.ts' \
  'moldes/react/types/retorno.ts'; do
  exigir_arquivo "$path"
done

for claude_file in 'CLAUDE.md' 'moldes/agents/CLAUDE.md'; do
  grep -Fq '@AGENTS.md' "${repo_root}/${claude_file}" || falhar "${claude_file} não importa AGENTS.md"
done

for claude_file in 'CLAUDE.md' 'moldes/agents/CLAUDE.md'; do
  linhas="$(wc -l <"${repo_root}/${claude_file}")"
  (( linhas <= 50 )) || falhar "${claude_file} excede o limite de 50 linhas (${linhas})"
done

for molde_agents in 'moldes/agents/AGENTS.md' 'moldes/agents/CLAUDE.md' 'moldes/agents/preferencias-por-stack.md'; do
  if grep -iqE 'grim(oire|[oó]rio)' "${repo_root}/${molde_agents}"; then
    falhar "${molde_agents} cita o Grimório; o texto vai para os projetos e não pode depender dele"
  fi
done

grep -Fq '{GRIMOIRE}/agents/fragments/gate-anti-slop.md' "${repo_root}/agents/skills/check-slop.md" \
  || falhar 'check-slop não referencia o gate anti-slop'

linhas_check_slop="$(wc -l <"${repo_root}/agents/skills/check-slop.md")"
(( linhas_check_slop <= 20 )) || falhar "check-slop excede o limite de 20 linhas (${linhas_check_slop})"
[[ ! -f "${repo_root}/agents/skills/check-overengineering.md" ]] \
  || falhar 'check-overengineering deve permanecer unificada em check-slop'

grep -Fq 'fabricante_id' "${repo_root}/moldes/laravel/app/Models/Carro.php" \
  || falhar 'model Carro sem relacionamento fabricante_id'
grep -Fq 'belongsTo(Fabricante::class)' "${repo_root}/moldes/laravel/app/Models/Carro.php" \
  || falhar 'model Carro sem belongsTo Fabricante'

for service in \
  'moldes/laravel/app/Services/Carro/Service.php' \
  'moldes/laravel/app/Services/Api/Carro/Service.php' \
  'moldes/laravel/app/Services/Fabricante/Service.php'; do
  grep -Fq 'LogHelper::logarErro' "${repo_root}/${service}" \
    || falhar "service sem LogHelper: ${service}"
done

for campo in fabricante_id modelo ano cor placa km valor data_lancamento; do
  grep -Fq "${campo}" "${repo_root}/moldes/react/types/carro.ts" || falhar "tipo React sem campo: ${campo}"
  grep -Fq "\`${campo}\`" "${repo_root}/moldes/contratos/carro.md" || falhar "contrato Carro sem campo: ${campo}"
done

if grep -REn "from ['\"]@/types['\"]" "${repo_root}/moldes/react" >/dev/null; then
  falhar 'molde React importa @/types em vez de um arquivo de tipo direto'
fi

[[ ! -f "${repo_root}/moldes/react/types/index.ts" ]] || falhar 'barrel de tipos não é permitido nos moldes React'

bash "${repo_root}/agents/scripts/validar-handoff.sh" \
  "${repo_root}/agents/scripts/fixtures/handoff-valido.md" >/dev/null

# O próprio modelo publicado na skill deve passar e voltar com o mesmo Markdown.
skill_execucao="${repo_root}/agents/skills/executar-plano.md"
validador_checkpoint="${script_dir}/validar-checkpoint.sh"
grep -Fq '{GRIMOIRE}/agents/scripts/validar-checkpoint.sh' "$skill_execucao" \
  || falhar 'executar-plano não exige a validação do checkpoint'
modelo=$(awk '
  /^### Template de checkpoint$/ { modelo = 1 }
  modelo && /^```markdown$/ { copiar = 1; next }
  copiar && /^```$/ { exit }
  copiar { print }
' "$skill_execucao")
arquivos_modelo=('[arquivo de entrada]' '[arquivo da próxima etapa]')
checkpoint=$(bash "$validador_checkpoint" <(printf '%s\n' "$modelo") '[nome]' "${arquivos_modelo[@]}")
[[ "$checkpoint" == "$modelo" ]] || falhar 'a saída do checkpoint diverge do template'
rotulo='**Contexto sem numeração**'
if bash "$validador_checkpoint" <(sed "s/^#### 1\..*/$rotulo/" <<< "$modelo") '[nome]' "${arquivos_modelo[@]}" >/dev/null 2>&1; then
  falhar 'checkpoint aceitou um rótulo em negrito no lugar da etapa numerada'
fi
if bash "$validador_checkpoint" <(printf '%s\n' "$modelo") '[nome]' "${arquivos_modelo[@]}" 'omitido.php' >/dev/null 2>&1; then
  falhar 'checkpoint aceitou a omissão de um arquivo da tarefa'
fi

convencoes="${repo_root}/agents/scripts/validar-convencoes-diff.sh"
fixtures="${repo_root}/agents/scripts/fixtures"

bash "$convencoes" --files \
  "${fixtures}/convencoes-php-valido.php" \
  "${fixtures}/Queries/Entidade/Queries-valido.js" \
  >/dev/null \
  || falhar 'validar-convencoes-diff.sh rejeitou fixture válido'

if bash "$convencoes" --files "${fixtures}/ConvencoesPhpInvalidoController.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar ConvencoesPhpInvalidoController.php'
fi

if bash "$convencoes" --files "${fixtures}/ConvencoesPhpComEspacoController.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar response JSON inline com espaço'
fi

if bash "$convencoes" --files "${fixtures}/RequestAllInvalidoController.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar request all em Controller com Form Request'
fi

if bash "$convencoes" --files "${fixtures}/SqlInterpoladoInvalido.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar SQL interpolado'
fi

if bash "$convencoes" --files "${fixtures}/Queries/Entidade/Queries-inline-fetch.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar Queries-inline-fetch.js'
fi

if bash "$convencoes" --files "${fixtures}/Queries/Entidade/Queries-sem-tratamento.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar Queries-sem-tratamento.js'
fi

if bash "$convencoes" --files "${fixtures}/Queries/Entidade/Queries-sem-headers.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar Queries-sem-headers.js'
fi

if bash "$convencoes" --files "${fixtures}/Queries/Entidade/Queries-axios.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar Queries-axios.js'
fi

if bash "$convencoes" --files "${fixtures}/Queries/Entidade/Queries-fetch-incompleto.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar Queries-fetch-incompleto.js'
fi

if bash "$convencoes" --files "${fixtures}/Queries/Entidade/Queries.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar Queries principal com gerarReferencia'
fi

if bash "$convencoes" --files "${fixtures}/Queries/ChaveComAspas/Queries.js" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar chave entre aspas em Query principal'
fi

if bash "$convencoes" --files "${fixtures}/app/Queries/StaticInvalida/Queries.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar método estático em Query principal'
fi

if bash "$convencoes" --files "${fixtures}/app/Queries/AssinaturaInvalida/Queries.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar assinatura inválida em Query principal'
fi

if bash "$convencoes" --files "${fixtures}/Queries/ClasseInvalida/Queries.ts" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar método público extra em Query TypeScript'
fi

if bash "$convencoes" --files "${fixtures}/ImportacoesSemSecao.ts" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar imports JS/TS sem seção'
fi

if bash "$convencoes" --files "${fixtures}/Pages/Entidade/Index.tsx" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar HTTP fora de Queries'
fi

if bash "$convencoes" --files "${fixtures}/app/Http/Controllers/Painel/Json/Entidade/EntidadeController.php" >/dev/null 2>&1; then
  falhar 'validar-convencoes-diff.sh deveria rejeitar leitura por alias de Query'
fi

grep -Fq 'gate-convencoes-codigo.md' "${repo_root}/agents/skills/executar-plano.md" \
  || falhar 'executar-plano não referencia gate-convencoes-codigo.md'

grep -Fq 'gate-convencoes-codigo.md' "${repo_root}/agents/skills/check-slop.md" \
  || falhar 'check-slop não referencia gate-convencoes-codigo.md'

grep -Fq 'validar-convencoes-diff.sh' "${repo_root}/agents/skills/sync-origin.md" \
  || falhar 'sync-origin não referencia validar-convencoes-diff.sh'

for skill in definir-modelagem definir-plano definir-plano-simples humanizar-artefato; do
  grep -Fq 'escrita-humanizada.md' "${repo_root}/agents/skills/${skill}.md" \
    || falhar "${skill} não referencia escrita-humanizada.md"
done

for skill in definir-plano definir-plano-simples; do
  grep -Fq 'docs/modelagem/{feature}/resumo.md' "${repo_root}/agents/skills/${skill}.md" \
    || falhar "${skill} não exige o resumo da feature"
done

quick_fix="${repo_root}/agents/skills/quick-fix.md"
[[ -f "$quick_fix" ]] || falhar 'quick-fix.md ausente'
for contrato in 'gate-anti-slop.md' 'gate-convencoes-codigo.md' 'validar-convencoes-diff.sh'; do
  grep -Fq "$contrato" "$quick_fix" || falhar "quick-fix.md não referencia ${contrato}"
done

printf 'grimório válido\n'
