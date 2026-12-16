# BTC Master Signal V1.1 Remix

Indicador Pine Script para TradingView que combina regime DCA, estocástico
multiframe, MACD e alertas webhook para acompanhar o ciclo de BTC.

> [!WARNING]
> Este projeto é experimental e educacional; não constitui recomendação de
> investimento. Os sinais não garantem lucros nem resultados financeiros.
> Valide toda estratégia em dados históricos e use gerenciamento de risco.

## Funcionalidades

- Regimes de acumulação, confirmação e distribuição.
- Estocástico diário, semanal e mensal.
- MACD no timeframe configurado pelo usuário.
- DCA sugerido por zona de ciclo.
- Painel visual e labels opcionais.
- Alertas compatíveis com webhook, incluindo Telegram.

## Instalação

1. Abra o TradingView.
2. Crie um indicador novo no Pine Editor.
3. Copie o conteúdo de `BTC_Master_Signal_V1.1_REMIX.pine`.
4. Clique em **Adicionar ao gráfico**.
5. Ajuste os grupos de parâmetros no menu de configurações.

O indicador usa a versão 6 do Pine Script.

## Alertas no Telegram

O código gera mensagens JSON para uso em um webhook. A API do Telegram exige
um bot configurado e o chat ID correto.

No TradingView:

1. Crie um alerta sobre este indicador.
2. Habilite notificações por webhook.
3. Aponte para `https://api.telegram.org/bot<TOKEN>/sendMessage`.
4. Configure o campo `Telegram Chat ID` no indicador.

Nunca publique o token do bot em commits ou screenshots. O campo `chatId`
deve permanecer vazio ou definido como um identificador privado em uma conta
local do TradingView.

### Política de disparo dos alertas

Os alertas Telegram são tratados como eventos de transição: cada condição
dispara uma vez quando passa de falsa para verdadeira. O evento é rearmado
quando a condição volta a ser falsa e pode disparar novamente em uma ativação
posterior. A emissão continua limitada ao fechamento do candle do gráfico.
Alertas de tipos diferentes permanecem independentes e podem ocorrer no mesmo
candle quando suas condições se sobrepõem.

## Desenvolvimento

Consulte [CONTRIBUTING.md](CONTRIBUTING.md) antes de enviar alterações.

Execute a validação local disponível no repositório:

```bash
./scripts/validate.sh
```

## Licença

O código-fonte está licenciado sob [Mozilla Public License 2.0](LICENSE).

## Versões

- `main`: desenvolvimento ativo.
- `v1.1-sandbox`: referência congelada da versão V1.1 apresentada neste
  repositório.
