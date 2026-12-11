#!/usr/bin/env bash
# Imprime somente a seção aprovada que será enviada ao dev.
set -euo pipefail

if (( $# < 3 )); then
  echo 'Uso: validar-checkpoint.sh progresso.md "Nome da tarefa" arquivo [arquivo ...]' >&2
  exit 1
fi

progresso=$1
titulo="## Task concluída — $2"
shift 2

printf '%s\n' "$@" | awk -v titulo="$titulo" '
  function falhar(mensagem) {
    print "checkpoint inválido: " mensagem > "/dev/stderr"
    erro = 1
    exit 1
  }
  BEGIN {
    split("Alterações|Arquivos alterados|Verificações|Riscos|Handoff", secoes, /[|]/)
  }
  FILENAME == "-" { esperados[$0] = 1; next }
  /^## / {
    selecionada = ($0 == titulo)
    if (selecionada && ++ocorrencias > 1) falhar("tarefa duplicada")
  }
  !selecionada { next }
  { texto = texto $0 "\n" }
  $0 == titulo || /^[[:space:]]*$/ { next }
  /^### / {
    if (secao && !itens) falhar("seção ou contexto sem itens antes de " $0)
    secao++
    if ($0 != "### " secoes[secao]) falhar("seção inesperada: " $0)
    itens = 0
    next
  }
  secao == 2 && /^#### / {
    if (contexto && !itens) falhar("contexto sem arquivos")
    contexto++
    if ($0 !~ ("^#### " contexto "[.] [^[:space:]]")) falhar("contexto esperado: #### " contexto ". Nome")
    itens = 0
    next
  }
  {
    if (!secao || $0 !~ /^- [^[:space:]]/) falhar("esperado um bullet: " $0)
    if (secao == 2) {
      if (!contexto) falhar("arquivo fora de um contexto numerado")
      if ($0 !~ /^- `[^`]+` — [^[:space:]]/) falhar("esperado: - `caminho` — explicação")
      split($0, campos, /`/)
      caminho = campos[2]
      if (!(caminho in esperados)) falhar("arquivo fora da lista da tarefa: " caminho)
      if (listados[caminho]++) falhar("arquivo duplicado: " caminho)
    }
    itens++
  }
  END {
    if (erro) exit 1
    if (!ocorrencias) falhar("tarefa não encontrada: " titulo)
    if (secao != 5 || !itens) falhar("checkpoint incompleto")
    for (caminho in esperados)
      if (!(caminho in listados)) falhar("falta o arquivo: " caminho)
    sub(/\n+$/, "", texto)
    print texto
  }
' - "$progresso"
