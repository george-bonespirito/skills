# Evidências

Consultado em dezembro de 2026. Força da evidência:

- **Estudo**: medição publicada, com limites indicados.
- **Documentação**: comportamento declarado pela ferramenta.
- **Teste local**: observado no Playwright 1.63.0.
- **Prática**: recomendação de autor ou organização experiente.
- **Heurística**: número razoável sem medição. Ajuste ao seu contexto.

## Teste gerado por IA precisa de prova de vermelho

| Afirmação | Força | Fonte e limite |
| --- | --- | --- |
| Teste gerado sobre código com defeito fixa o defeito mais do que o revela: 8,4% a 16,9% dos testes contra 2,4% a 4,8% | Estudo | [Charoosaei, Richter e Papadakis](https://arxiv.org/pdf/2610.11835). 145 PRs de SciPy, Qiskit e pandas, defeitos artificiais, um modelo (Claude Haiku 4.5) |
| O modelo acerta menos ao julgar asserções quando o código está errado: de 41–46% para 32–37% | Estudo | [Konstantinou, Degiovanni e Papadakis](https://arxiv.org/html/2410.21136v1). Java, GPT-3.5-turbo, modelo antigo |
| Exigir que o teste falhe no código defeituoso e passe no correto funciona em escala: engenheiros aceitaram 73% dos testes | Estudo | [Meta, ACH](https://arxiv.org/html/2501.12862v1). Testes voltados a privacidade, uma empresa |
| Cobertura de linha não mede valor: 49% desses testes não aumentaram cobertura | Estudo | Mesma fonte |

**Limite importante:** esses estudos medem testes de código (classes e bibliotecas), não de browser. Aplicar a E2E é inferência nossa, plausível porque o problema está na origem do valor esperado, não no nível do teste.

## Geração de E2E por LLM ainda exige curadoria

| Afirmação | Força | Fonte e limite |
| --- | --- | --- |
| Scripts gerados precisaram de 10% de linhas alteradas em média, com um caso de 49% | Estudo | [GenIA-E2ETest](https://arxiv.org/html/2510.01024v1). 2 apps, 12 casos, gpt-4o-mini |
| Com modelos locais, a melhor configuração executou 39% dos testes | Estudo | [Moretti et al., ESEM 2026](https://drops.dagstuhl.de/storage/00lipics/lipics-vol394-esem2026/LIPIcs.ESEM.2026.88/LIPIcs.ESEM.2026.88.pdf). 1 app, Llama 3.3 70B |
| "A maioria dos testes gerados é descartável" | Heurística | Artigo original. Não achamos medição |

## Pirâmide, tamanho e flake

| Afirmação | Força | Fonte e limite |
| --- | --- | --- |
| Teste grande é mais flaky: 0,5% dos pequenos, 1,6% dos médios, 14% dos grandes em uma semana | Estudo | [Google, 2017](https://testing.googleblog.com/2017/04/where-do-our-flaky-tests-come-from.html). O tamanho explica mais que a ferramenta |
| 84% das transições de verde para vermelho envolviam teste flaky | Estudo | [Google, 2016](https://testing.googleblog.com/2016/05/flaky-tests-at-google-and-how-we.html) |
| Teste flaky também acha bug: revelou mais de 1/3 das regressões, e classificadores de flake perderam 76,2% delas | Estudo | [Haben et al., CI do Chromium](https://arxiv.org/abs/2302.10594v1) |
| 70/20/10 é ponto de partida; a forma da pirâmide importa mais que o número | Prática | [Google, 2015](https://testing.googleblog.com/2015/04/just-say-no-to-more-end-to-end-tests.html) |
| Quarentena precisa de limite, como 8 testes ou uma semana | Prática | [Fowler](https://www.martinfowler.com/articles/nonDeterminism.html). Os dois números são exemplos dele |
| Quarentena pode esconder corrida real no produto | Prática | Google, 2016, acima |
| Código 0 com teste flaky ou pulado | Teste local | `failOnFlakyTests` e reporter mudam para 1 |

## Camadas e tempo

| Afirmação | Força | Fonte e limite |
| --- | --- | --- |
| Feedback de testes automatizados em menos de 10 min, local e no CI | Prática | [DORA](https://dora.dev/capabilities/test-automation/). Vale para o conjunto, não só E2E |
| Desenvolvedores mantêm os testes; suíte sem curadoria é armadilha | Prática | DORA, acima |
| Teste em produção complementa o pré-deploy e se parece com monitoramento caixa-preta | Prática | [Google SRE](https://sre.google/sre-book/testing-reliability/) |
| Dublê precisa de teste de contrato, frequente e fora do pipeline de deploy | Prática | [Fowler](https://www.martinfowler.com/articles/nonDeterminism.html) |
| 5 a 10 jornadas sintéticas; um entra, um sai; `--repeat-each=10`; faxina mensal | Heurística | Os dois primeiros vêm do artigo original, os demais são nossos |
| Rollback rápido permite gate menor, exceto para efeito irreversível | Heurística | A regra é do artigo original; a exceção é nossa |

## Playwright

| Afirmação | Força | Fonte |
| --- | --- | --- |
| `--only-changed` é heurística e pode perder testes; rode a suíte completa depois | Documentação | [CI](https://playwright.dev/docs/ci) |
| `--only-changed` seleciona zero testes, código 0, se só a aplicação mudou | Teste local | Com import direto do arquivo alterado, seleciona |
| Locator voltado ao usuário, asserção que espera, isolamento, mock de terceiros | Documentação | [Best practices](https://playwright.dev/docs/best-practices) |
| O healer devolve teste pulado quando julga a funcionalidade quebrada | Documentação | [Test agents](https://playwright.dev/docs/test-agents) |
| O healer é instruído a corrigir valores esperados | Teste local | Definição do agente no pacote 1.63.0 |
| HAR casa URL, método e corpo de POST de forma estrita | Documentação | [Mock](https://playwright.dev/docs/mock) |

## Feature flags e LLM

| Afirmação | Força | Fonte |
| --- | --- | --- |
| Teste a configuração que vai para produção e o fallback desligado | Prática | [Feature Toggles](https://martinfowler.com/articles/feature-toggles.html) |
| Override por cookie ou header pode ser alterado pelo usuário | Prática | Mesma fonte |
| Provider em memória existe para testes | Documentação | [OpenFeature](https://openfeature.dev/specification/appendix-a/) |
| Eval usa várias tentativas; com 75% por tentativa, acertar 3 de 3 cai para cerca de 42% | Documentação | [Anthropic](https://www.anthropic.com/research/demystifying-evals-for-ai-agents) |
