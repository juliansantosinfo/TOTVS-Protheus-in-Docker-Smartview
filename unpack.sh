#!/usr/bin/env bash
#
# ==============================================================================
# SCRIPT:      unpack.sh
# DESCRIÇÃO:   Processa e descompacta pacotes de dependências do diretório 'packages'
#              para as pastas correspondentes no projeto TOTVS Protheus.
# AUTOR:       Julian de Almeida Santos
# DATA:        2026-02-28
# USO:         ./unpack.sh [appserver|webapp|rpo|helps|dictionaries|menus|all]
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# 🛠️ CONFIGURAÇÕES E CAMINHOS
# ------------------------------------------------------------------------------

# Diretórios base
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_DIR="${BASE_DIR}/packages"
TOTVS_DIR="${BASE_DIR}/totvs"
SMARTVIEW_DIR="${TOTVS_DIR}/smartview"
VERSIONS_FILE="${BASE_DIR}/versions.env"

# Cores para logs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# ------------------------------------------------------------------------------
# 📢 FUNÇÕES DE LOG
# ------------------------------------------------------------------------------

log_info()    { echo -e "ℹ️  $1"; }
log_success() { echo -e "${GREEN}✅ $1${NC}"; }
log_warn()    { echo -e "${YELLOW}⚠️  $1${NC}"; }
log_error()   { echo -e "${RED}❌ $1${NC}"; exit 1; }

# ------------------------------------------------------------------------------
# 🔍 VALIDAÇÕES INICIAIS
# ------------------------------------------------------------------------------

if [[ ! -f "$VERSIONS_FILE" ]]; then
    log_error "Arquivo de versões não encontrado em: $VERSIONS_FILE"
fi

# shellcheck source=/dev/null
source "$VERSIONS_FILE"

if [[ -z "${SMARTVIEW_VERSION:-}" ]]; then
    log_error "A variável 'SMARTVIEW_VERSION' não está definida no arquivo $VERSIONS_FILE"
fi

# ------------------------------------------------------------------------------
# 🚀 PROCESSAMENTO DO SMARTVIEW BINARY (TAR.GZ + VALIDAÇÃO)
# ------------------------------------------------------------------------------

process_smartview() {
    echo "------------------------------------------------------------------------"
    log_info "Iniciando processamento do binário do Smartview..."

    local found_file=""
    found_file=$(find "$PACKAGES_DIR" -maxdepth 1 -iname "*-linux-x64.zip" -print -quit)

    if [[ -z "$found_file" ]]; then
        log_warn "Nenhum pacote de binário encontrado em '$PACKAGES_DIR' com '-linux-x64.zip'. Pulando..."
        return
    fi

    local filename
    filename=$(basename "$found_file")
    
    local file_version
    file_version=$(echo "$filename" | sed -n 's/\([0-9.]*\)-linux-x64.zip/\1/p')

    if [[ -z "$file_version" ]]; then
        log_error "Não foi possível extrair a versão do arquivo: $filename"
    fi

    log_info "Arquivo localizado: $filename"
    log_info "Versão detectada: $file_version"

    if [[ "$file_version" != "$SMARTVIEW_VERSION" ]]; then
        echo -e "${RED}🚨 ERRO: Versão do arquivo (${file_version}) diverge do versions.env (${SMARTVIEW_VERSION})${NC}"
        exit 1
    fi

    log_info "Descompactando para: $SMARTVIEW_DIR..."
    mkdir -p "$SMARTVIEW_DIR"
    unzip -o "$found_file" -d "$SMARTVIEW_DIR"
    
    log_success "Binário do Smartview descompactado com sucesso!"
}

# ------------------------------------------------------------------------------
# 🏁 EXECUÇÃO PRINCIPAL
# ------------------------------------------------------------------------------

main() {
    
    log_info "🚀 Iniciando o script de descompactação de dependências..."
    
    process_smartview
    
    echo "------------------------------------------------------------------------"
    log_success "Processamento concluído!"
}

main "$@"
