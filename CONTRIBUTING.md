# Como contribuir

Obrigado por contribuir com o BTC Master Signal.

## Ambiente

- TradingView com Pine Script Editor.
- Git e GitHub.
- Bash para executar o validador local.

Não é necessário instalar dependências Node.js, Python ou Docker.

## Antes de começar

1. Abra uma issue ou comente em uma issue existente para alinhar a mudança.
2. Crie uma branch curta e descritiva a partir de `main`.
3. Nunca envie tokens, chaves, IDs privados ou dados pessoais.

## Alterando o indicador

- Preserve `//@version=6`.
- Mantenha nomes e comentários coerentes com o idioma já usado no arquivo.
- Explique cálculos não óbvios em comentários curtos.
- Evite alterar parâmetros padrão sem justificar o impacto.
- Preserve `lookahead=barmerge.lookahead_off` em chamadas de segurança.
- Teste no gráfico diário e em timeframe menores antes de enviar.
- Verifique que mensagens de alerta continuam como JSON válido.

Mudanças em cálculos devem incluir um exemplo reproduzível: ativo, timeframe,
intervalo analisado, entrada anterior, entrada nova e motivo esperado.

## Validação local

```bash
./scripts/validate.sh
```

Esse script verifica estrutura básica dos arquivos versionados. A validação
final deve incluir também revisão manual no TradingView, pois o ambiente não
possui um compilador Pine Script local.

## Pull requests

- Use o template de pull request.
- Mantenha a descrição curta, mas inclua testes realizados.
- Vincule issues relacionadas.
- Não faça commit de arquivos gerados pelo TradingView.
- Não use `git push --force` em `main`.

## Reporte de bugs

Use o template de bug e informe:

- Versão do Pine Script.
- Ativo e exchange.
- Timeframe.
- Intervalo da observação.
- Configurações alteradas.
- Resultado esperado e resultado observado.
