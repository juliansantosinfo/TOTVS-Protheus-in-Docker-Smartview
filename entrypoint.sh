#!/bin/bash
#
# ==============================================================================
# SCRIPT: entrypoint.sh
# DESCRIÇÃO: Ponto de entrada do container TOTVS SmartView. Gerencia extração 
#            de recursos, inicialização do SmartView e monitoramento de logs.
# AUTOR: Julian de Almeida Santos
# DATA: 2025-02-05
# USO: ./entrypoint.sh
# ==============================================================================

# Ativa modo de depuração se a variável DEBUG_SCRIPT estiver como true/1/yes
if [[ "${DEBUG_SCRIPT:-}" =~ ^(true|1|yes|y)$ ]]; then
    set -x
fi

set -euo pipefail

## 🚀 VARIÁVEIS DE CONFIGURAÇÃO

TOTVS_DIR="/totvs"
SMARTVIEW_DIR="${TOTVS_DIR}/smartview"

## 🚀 FUNÇÕES DE CONTROLE DO SMARTVIEW

start_smartview() {
  echo "🚀 Iniciando serviço TOTVS SmartView..."
  cd "$SMARTVIEW_DIR"

  ./TReports.Agent --urls http://*:7019
}

stop_smartview() {
  echo "🛑 Finalizando serviço TOTVS SmartView..."
  pkill -f TReports.Agent || echo "ℹ️ Nenhum processo do SmartView encontrado."
}

## 🚀 FUNÇÃO PRINCIPAL DE EXECUÇÃO

main() {
  echo ""
  echo "------------------------------------------------------"
  echo "🚀 INÍCIO DA EXECUÇÃO PRINCIPAL"
  echo "------------------------------------------------------"
    
  start_smartview
}

## 🚀 EXECUÇÃO FINAL

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi
