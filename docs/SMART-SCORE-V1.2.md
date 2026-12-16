# Smart Score — BTC Master Signal V1.2

**Status:** documentação do comportamento implementado  
**Código de referência:** `BTC_Master_Signal_V1.2_Smart_Signal.pine`  
**Branch:** `feature/v1.2-modern-dashboard`

## 1. O que significa SMART 60+

`SMART 60+` é um marcador de evento: aparece quando o `signalScore` cruza o limite normal configurado de baixo para cima.

A condição implementada é:

```pine
smartEntradaNormal = ativarSmartScore and
     ta.crossover(signalScore, nivelScoreNormal) and
     not smartEntradaForte
```

Com o valor padrão `nivelScoreNormal = 60`, o marcador indica que a pontuação passou de um valor abaixo de 60 para um valor acima de 60. Não significa alta de 60%, nem probabilidade de 60% de valorização, nem garantia de compra.

O marcador é um evento de cruzamento, não um estado contínuo. Se o score permanecer acima de 60, o rótulo não é repetido em todas as barras. Se o score cair e depois cruzar novamente o limite, poderá ocorrer outro evento.

O marcador `SMART 80+` tem a mesma lógica para o limite forte (`nivelScoreForte`). Quando os dois limites poderiam ser cruzados na mesma barra, `smartEntradaForte` tem precedência e `smartEntradaNormal` é suprimido por `not smartEntradaForte`.

## 2. Composição do score

O score é uma soma determinística de seis componentes binários ou discretos, com máximo total de 100 pontos:

| Componente | Regra implementada | Pontos máximos |
|---|---|---:|
| DCA | Zona A ou B: 25; zona C: 12; zonas D/E: 0 | 25 |
| Macro | `kTF > dTF` no timeframe do Estocástico Macro | 20 |
| MACD | `macdBullish` (posição MACD = bullish) | 20 |
| Stoch diário | `kD > dD` e `kD < 80` | 15 |
| Bear Serial | Filtro Bear Serial inativo | 10 |
| Tendência semanal | Fechamento da última semana concluída acima da EMA semanal confirmada | 10 |
| **Total máximo** | | **100** |

Equivalente à implementação:

```pine
scoreDCA = zonaA or zonaB ? 25 : zonaC ? 12 : 0
scoreMacro = kTF > dTF ? 20 : 0
scoreMACD = macdBullish ? 20 : 0
scoreStoch = kD > dD and kD < 80 ? 15 : 0
scoreBear = not bearSerialAtivo ? 10 : 0
scoreTrend = tendenciaWeeklyBull ? 10 : 0

signalScoreRaw = scoreDCA + scoreMacro + scoreMACD +
                 scoreStoch + scoreBear + scoreTrend
signalScore = ativarSmartScore ? signalScoreRaw : 0
```

### Observações sobre os componentes

- **DCA:** as zonas A/B recebem a pontuação máxima; C recebe 12; D/E não pontuam. A zona deriva de `dTF`, conforme os limites definidos em `f_zonasDCA`.
- **Macro:** considera apenas a relação entre K e D (`kTF > dTF`); não exige cruzamento recente.
- **MACD:** usa o estado `pos`, calculado pela relação entre MACD e sua linha de sinal no timeframe configurado.
- **Stoch diário:** exige K acima de D e K abaixo de 80. K igual ou superior a 80 não pontua.
- **Bear Serial:** os 10 pontos são concedidos quando `bearSerialAtivo` é falso. Se o filtro estiver desativado pelo input, `bearSerialAtivo` também fica falso e este componente concede os 10 pontos.
- **Weekly Trend:** compara o fechamento e a EMA da última semana concluída. A série semanal usa `[1]` com `lookahead_on` para não depender da semana ainda em formação.

## 3. Classificação

Os limites são configuráveis nos inputs do grupo **Smart Signal V1.2**. Valores padrão:

| Score | Classificação padrão |
|---:|---|
| 80–100 | FORTE |
| 60–79 | NORMAL |
| 40–59 | FRACO |
| 0–39 | BAIXO |

A classificação é calculada em ordem decrescente de limite: FORTE, NORMAL, FRACO e BAIXO. Se `ativarSmartScore` estiver desativado, a pontuação exibida é 0 e a classificação é `DESATIVADO`.

Os limites podem ser alterados pelo usuário. Portanto, a tabela acima descreve somente a configuração padrão, não uma faixa fixa imutável.

## 4. Exemplo de leitura de 60 pontos

Uma composição possível de 60 pontos é:

- DCA em zona A/B: 25
- Estocástico Macro com K acima de D: 20
- MACD não bullish: 0
- Estocástico diário sem a condição exigida: 0
- Bear Serial ativo: 0
- Tendência semanal positiva: 10
- **Total: 55 pontos**

Este exemplo demonstra que a pontuação não pode ser inferida apenas pelo nome do marcador. Para atingir 60, a soma efetiva dos componentes precisa ser consultada no painel. Outra composição matematicamente possível é 25 + 20 + 0 + 15 + 0 + 0 = 60.

O painel mostra a pontuação total e os valores individuais para permitir essa conferência.

## 5. Relação com BUY/SELL e alertas

O Smart Score é uma camada de pontuação adicional. Ele não substitui nem redefine as condições existentes de `bullSignal`, `bearSignal`, `entradaForte`, `entradaFraca`, `saidaTotal` ou demais regras de entrada e saída.

Em particular:

- `SMART 60+` não é, por si só, a mesma condição que `BUY Macro`.
- A passagem do score pelo limite não comprova que todas as regras de entrada do motor principal foram satisfeitas.
- O alerta Telegram `SMART_BUY_NORMAL` é emitido quando `smartEntradaNormal` é verdadeiro em uma barra confirmada (`barstate.isconfirmed`).
- O marcador gráfico é controlado por `mostrarScoreGrafico`; os cálculos e a classificação são controlados por `ativarSmartScore`.

## 6. Limitações e interpretação correta

1. **Não é probabilidade:** 60/100 é uma pontuação de regras, não uma probabilidade calibrada de alta, retorno esperado ou taxa de acerto.
2. **Não é previsão de preço:** o score resume condições observadas; não prevê magnitude nem duração de movimento.
3. **Não é uma ordem autônoma:** deve ser lido junto ao regime, aos sinais do motor principal, ao contexto do ativo/timeframe e ao risco da operação.
4. **Pesos são regras de projeto:** os pontos refletem os pesos codificados, não uma validação estatística de que cada fator tem poder preditivo proporcional.
5. **Limites configuráveis:** mudar os inputs de score altera a classificação e os eventos de cruzamento, sem alterar a soma dos componentes.

## 7. Escopo de preservação

Esta documentação descreve o código V1.2 existente. Não altera fórmulas, pesos, filtros, sinais, alertas, timeframes ou parâmetros. A V1.1 permanece congelada e fora do escopo desta documentação.
