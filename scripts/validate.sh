#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

fail=0

check_file() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        printf 'ERROR: missing required file: %s\n' "$file"
        fail=1
    fi
}

check_file "BTC_Master_Signal_V1.1_REMIX.pine"
check_file "README.md"
check_file "CONTRIBUTING.md"
check_file "LICENSE"

if [[ -f BTC_Master_Signal_V1.1_REMIX.pine ]]; then
    first_line="$(head -n 1 BTC_Master_Signal_V1.1_REMIX.pine)"
    if [[ "$first_line" != "//@version=6" ]]; then
        printf 'ERROR: BTC_Master_Signal_V1.1_REMIX.pine must start with //@version=6\n'
        fail=1
    fi

    if grep -nE '(bot[[:space:]_:=-]*[0-9]{5,}:[A-Za-z0-9_-]{20,}|(api[_-]?key|secret|token)[[:space:]_:=-]*[A-Za-z0-9+/=_-]{16,})' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: possible secret found in Pine source\n'
        fail=1
    fi

    if grep -n $'\t' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: tabs found in Pine source; use spaces\n'
        fail=1
    fi

    if ! grep -q 'var table painel = table.new' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: modern dashboard table is missing\\n'
        fail=1
    fi

    if ! grep -q 'table.clear(painel' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: dashboard clear/update path is missing\\n'
        fail=1
    fi

    if grep -q 'var label painelLabel' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: legacy floating dashboard label must be removed\\n'
        fail=1
    fi


    if grep -n 'lookahead=barmerge.lookahead_off' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: unconfirmed MTF request still uses lookahead_off\\n'
        fail=1
    fi

    if ! grep -q 'f_stoch_macro_confirmed()' BTC_Master_Signal_V1.1_REMIX.pine ||
       ! grep -q 'f_stoch_mtf_confirmed(len,ks,ds)' BTC_Master_Signal_V1.1_REMIX.pine ||
       ! grep -q 'f_macd_confirmed(fast,slow,sig)' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: confirmed MTF helper functions are incomplete\\n'
        fail=1
    fi

    if ! grep -q 'lookahead=barmerge.lookahead_on' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: confirmed MTF requests must use lookahead_on\\n'
        fail=1
    fi

    if ! grep -q 'f_novo_evento(condicao)' BTC_Master_Signal_V1.1_REMIX.pine; then
        printf 'ERROR: event engine transition helper is missing\\n'
        fail=1
    fi

    for event in eventoGatilhoCompra eventoGatilhoVenda eventoBullMacro eventoBearMacro eventoExitMacro eventoEntradaForte eventoEntradaFraca eventoSaidaParcial eventoSaidaAgressiva eventoMudancaRegime; do
        if ! grep -q "if ${event}" BTC_Master_Signal_V1.1_REMIX.pine; then
            printf 'ERROR: Telegram alert is not gated by %s\\n' "$event"
            fail=1
        fi
    done

fi

if (( fail == 0)); then
    printf 'Validation passed: repository structure and basic source checks.\n'
else
    exit 1
fi
