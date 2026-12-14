#!/usr/bin/env bash
# Sincroniza as preferências de código e trabalho na raiz do projeto consumidor.
set -euo pipefail

if (($#)); then
  printf 'uso: execute %s na raiz do projeto consumidor, sem argumentos\n' "$0" >&2
  exit 1
fi

script_dir="$(cd "$(dirname "$0")" && pwd)"
grimoire="$(cd "${script_dir}/../.." && pwd)"
molde="${grimoire}/moldes/agents/AGENTS.md"
regras_stack="${grimoire}/moldes/agents/preferencias-por-stack.md"

extrair_secao() {
  local titulo="$1"
  local fonte="$2"
  local secao
  secao="$(awk -v titulo="$titulo" '
    /^#+[[:space:]]/ { copiar = ($0 == titulo) }
    $0 == titulo { encontrados++ }
    copiar { print }
    END { if (encontrados != 1) exit 1 }
  ' "$fonte")" || return 1
  if [[ "$secao" != "$titulo"$'\n\n- '* ]]; then
    printf 'erro: seção ausente ou inválida: %s em %s\n' "$titulo" "$fonte" >&2
    return 1
  fi
  printf '%s\n' "$secao"
}

listar_dependencias() {
  if command -v node >/dev/null 2>&1; then
    node -e '
      const [arquivo, ...grupos] = process.argv.slice(1);
      const manifesto = JSON.parse(require("fs").readFileSync(arquivo, "utf8"));
      for (const grupo of grupos) {
        for (const nome of Object.keys(manifesto[grupo] || {})) console.log(nome);
      }
    ' "$@"
  elif command -v php >/dev/null 2>&1; then
    php -r '
      $manifesto = json_decode(file_get_contents($argv[1]), true, 512, JSON_THROW_ON_ERROR);
      foreach (array_slice($argv, 2) as $grupo) {
          foreach (array_keys($manifesto[$grupo] ?? []) as $nome) echo $nome, PHP_EOL;
      }
    ' -- "$@"
  else
    printf 'erro: a sincronização precisa de Node.js ou PHP para ler %s\n' "$1" >&2
    return 1
  fi
}

preferencias_codigo="$(extrair_secao '## Preferências de Código' "$molde")"
preferencias_trabalho="$(extrair_secao '## Preferências de Trabalho' "$molde")"

if [[ -f composer.json && -f artisan ]]; then
  dependencias="$(listar_dependencias composer.json require require-dev)"
  if grep -Fxq 'laravel/framework' <<< "$dependencias"; then
    laravel="$(extrair_secao '### Laravel' "$regras_stack")"
    preferencias_codigo+=$'\n\n'"$laravel"
  fi
fi

if [[ -f package.json ]]; then
  dependencias="$(listar_dependencias package.json dependencies devDependencies peerDependencies optionalDependencies)"
  if grep -Fxq 'react' <<< "$dependencias"; then
    react="$(extrair_secao '### React' "$regras_stack")"
    preferencias_codigo+=$'\n\n'"$react"
  fi
fi

sincronizar() (
  local arquivo="$1"
  local temporario
  local original
  if [[ ! -f "$arquivo" || -L "$arquivo" ]]; then
    printf 'erro: execute na raiz do projeto com um AGENTS.md regular\n' >&2
    return 1
  fi
  original="$(cksum < "$arquivo")"
  temporario="$(mktemp "${arquivo}.XXXXXX")"
  trap 'rm -f -- "$temporario"' EXIT
  cp -p -- "$arquivo" "$temporario"

  if ! PREFERENCIAS_CODIGO="$preferencias_codigo" PREFERENCIAS_TRABALHO="$preferencias_trabalho" awk '
    BEGIN {
      codigo = "## Preferências de Código"
      trabalho = "## Preferências de Trabalho"
      secoes[codigo] = ENVIRON["PREFERENCIAS_CODIGO"]
      secoes[trabalho] = ENVIRON["PREFERENCIAS_TRABALHO"]
    }
    /^ ? ? ?(```|~~~)/ { cercado = !cercado }
    !cercado && ($0 in secoes) {
      if (encontrados[$0]++) { duplicada = 1; exit 1 }
      if (substituindo) print ""
      print secoes[$0]
      substituindo = 1
      next
    }
    substituindo && !cercado && /^##?[[:space:]]/ {
      print ""
      substituindo = 0
    }
    !substituindo { print }
    END {
      if (duplicada) exit 1
      if (!encontrados[codigo]) {
        if (NR && $0 != "") print ""
        print secoes[codigo]
      }
      if (!encontrados[trabalho]) {
        if (NR || !encontrados[codigo]) print ""
        print secoes[trabalho]
      }
    }
  ' "$arquivo" > "$temporario"; then
    printf 'erro: seção duplicada em %s\n' "$arquivo" >&2
    return 1
  fi

  if ! cmp -s "$arquivo" "$temporario"; then
    if [[ -L "$arquivo" || "$(cksum < "$arquivo")" != "$original" ]]; then
      printf 'erro: %s mudou durante a sincronização\n' "$arquivo" >&2
      return 1
    fi
    mv -- "$temporario" "$arquivo"
    printf 'preferências atualizadas: %s\n' "$arquivo"
  fi
)

sincronizar ./AGENTS.md

# Quem clona o app pode não ter o Grimório: os arquivos locais não podem citá-lo.
recusar_citacao_grimorio() {
  local arquivo citacoes
  local encontrou=0
  for arquivo in AGENTS.md CLAUDE.md; do
    [[ -f "$arquivo" ]] || continue
    if citacoes="$(grep -inE 'grim(oire|[oó]rio)' -- "$arquivo")"; then
      printf 'erro: %s cita o Grimório; escreva a regra por extenso, sem referência a ele:\n%s\n' \
        "$arquivo" "$citacoes" >&2
      encontrou=1
    fi
  done
  return "$encontrou"
}

projeto="$(pwd -P)"
if [[ "$projeto" != "$(cd "$grimoire" && pwd -P)" ]]; then
  recusar_citacao_grimorio
fi
