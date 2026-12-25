---
name: testes-e2e-na-era-da-ia
description: "Use ao planejar, escrever, revisar, reparar ou podar testes E2E (especialmente Playwright) em projetos com agentes de IA: decidir se um teste gerado fica ou é descartado, montar camadas no CI, tratar flake e quarentena, testar feature flags e features com LLM."
license: MIT
metadata:
  version: 0.2.0
---

# Testes E2E na Era da IA

**Escrever** um teste E2E ficou barato. **Rodar, manter e confiar** nele não ficou. Por isso separe:

- **Loop do agente**: descartável. Vale qualquer teste que ajude a validar a tarefa local.
- **Gate**: o conjunto curado que bloqueia merge ou deploy. Cada teste precisa merecer a vaga.

Um teste passa do loop para o gate só com **prova de vermelho**: alguém o viu falhar pelo motivo certo. Teste gerado a partir do código tende a confirmar o que o código faz, inclusive o bug.

## Escolha o caminho

| Tarefa | Siga |
| --- | --- |
| Validar uma mudança ou escrever teste | [Do rascunho ao gate](#do-rascunho-ao-gate) |
| Revisar teste escrito por agente | [Review](#review) |
| Teste vermelho ou flaky | [Reparo e flake](#reparo-e-flake) |
| Montar ou reorganizar a suíte e o CI | [Camadas](#camadas) e [`references/playwright.md`](references/playwright.md) |
| Definir regras do repositório para agentes | [Governança](#governança) |
| Fluxo com feature flag ou LLM | [Feature flags](#feature-flags) ou [Features com LLM](#features-com-llm) |

Leia [`references/evidencias.md`](references/evidencias.md) quando alguém questionar uma regra, pedir a fonte ou quiser mudar um número. Lá está o que é evidência, o que é documentação e o que é só heurística.

## Do rascunho ao gate

1. **Ache a jornada.** Consulte o catálogo de jornadas (ver [Governança](#governança)) pelos caminhos alterados. Se a jornada já tem teste, atualize-o. Pronto quando você souber dizer qual jornada mudou ou que nenhuma mudou.
2. **Valide no rascunho.** Escreva em `e2e/.scratch/` e rode a jornada afetada pelo nome ou arquivo. `--only-changed` só enxerga o grafo de imports dos testes: se só a aplicação mudou, ele seleciona zero testes e sai com código 0. Pronto quando o relatório mostrar um número de testes executados maior que zero.
3. **Escolha a camada mais baixa que pega o bug.** Desça a lista e pare na primeira que serve:
   1. unidade ou componente: regra, cálculo, estado de tela;
   2. API ou contrato: formato e semântica entre serviços;
   3. browser com backend mockado: comportamento da interface, erro, carregamento, vazio;
   4. full stack: só quando o risco está na integração real (sessão, redirecionamento, pagamento, consistência entre serviços).
4. **Tire o valor esperado do requisito.** Use critério de aceite, spec ou relato do bug. Se a única fonte é a tela atual, o teste é rascunho.
5. **Faça a prova de vermelho.** Para bug, rode o teste no código sem a correção. Para feature, quebre o comportamento protegido (inverta a condição, devolva erro na API) e rode. Desfaça a quebra e rode de novo. Pronto quando houver uma falha **na asserção**, não em timeout ou locator, seguida de verde.
6. **Decida o destino.** Promova se cobre jornada do catálogo ou bug que escapou, nada mais baixo pega e a prova de vermelho está no PR. Em qualquer outro caso, inclusive na dúvida, descarte.

## Camadas

Escolha a camada pelo **custo de um bug escapar**, pela **velocidade de detectar** e pela **velocidade de reverter**. Rollback rápido só justifica gate menor quando o efeito é reversível: cobrança, e-mail enviado, dado corrompido e migração destrutiva não voltam com o deploy, então ficam no gate.

| Camada | Escopo | Bloqueia | Regra |
| --- | --- | --- | --- |
| **PR (smoke)** | Jornadas críticas, mockadas quando possível | Merge | Teto de 10 min, imposto por configuração |
| **Merge na `main`** | Regressão completa contra staging | Deploy | Full stack antes do deploy |
| **Nightly** | Outros browsers, mobile, variantes de flag | Não | Dono e prazo para cada falha |
| **Produção (synthetic)** | 5 a 10 jornadas principais | Não | Alerta o plantão |

- Os 10 min valem para **todo** o feedback do PR, não só para o E2E. Se unidade e build já gastam 6, sobram 4.
- Sharding reduz a espera, não o custo nem o flake. Mais shards não justificam mais testes.
- O sintético escreve em produção: use conta de teste identificável, operação idempotente ou com limpeza, e exclua esse tráfego das métricas de negócio.

### Mock sem contrato é verde falso

Mock congela a API do dia em que foi escrito. Todo endpoint mockado no gate precisa de um teste de contrato contra o serviço real, fora do gate do PR, que avise quando os dois divergirem. Os detalhes de `page.route`, HAR e service worker estão em [`references/playwright.md`](references/playwright.md#mock).

## Review

O PR que promove um teste ao gate mostra os cinco itens. Falta um, volta para rascunho.

1. **Prova de vermelho**: o que foi quebrado e a mensagem da falha.
2. **Origem do valor esperado**: link do requisito ou do bug.
3. **Camada**: por que uma mais baixa não pega.
4. **Vaga**: o smoke continua dentro do teto. Se não, diga qual teste sai.
5. **Estabilidade**: `--repeat-each=10` verde, sem retry.

No código, confira:

- locator por papel, rótulo ou texto; `data-testid` quando não houver nome acessível;
- asserção que espera (`await expect(locator).toBeVisible()`), nunca pausa fixa como `waitForTimeout`;
- asserção sobre o resultado para o usuário (pedido criado, saldo alterado), não só "a página abriu";
- dados criados pelo próprio teste, que roda sozinho e em qualquer ordem.

## Reparo e flake

### Teste vermelho

Antes de editar, classifique com o trace: **produto**, **teste** ou **ambiente**. Se houver OpenTelemetry, use o trace do backend para localizar o serviço que falhou.

| Causa | O agente pode | Precisa de humano |
| --- | --- | --- |
| Produto | Corrigir o produto | Mudar o requisito |
| Teste | Trocar locator, espera ou preparação de dados | Trocar o valor esperado ou remover asserção |
| Ambiente | Registrar e reexecutar | Tirar o teste do gate |

Reparador automático (como o `healer` do Playwright) tem instrução para ajustar valores esperados e, se não conseguir, marcar `test.fixme()`. Teste pulado sai com código 0, então o gate fica verde sem cobrir a jornada. Faça o gate falhar com teste pulado: o reporter está em [`references/playwright.md`](references/playwright.md#gate-que-não-aceita-teste-pulado).

### Flake

Flake é sinal, não ruído: pode ser corrida real no produto. O retry serve para **detectar**, e o Playwright sai com código 0 quando o teste só passa no retry.

1. No smoke, ligue `failOnFlakyTests`. O conjunto é pequeno e cabe exigir estabilidade.
2. Na regressão, deixe o retry seguir, mas registre cada flaky com o trace.
3. Reincidiu: marque `@quarantine`, abra issue com dono e prazo. A quarentena continua rodando fora do gate.
4. Limite a quarentena a **8 testes ou 7 dias**, o que vier primeiro. Estourou: conserte, rebaixe de camada ou apague.
5. Jornada crítica em quarentena está **descoberta**. Diga isso no PR e ponha outra proteção no lugar (teste de API, sintético ou checagem manual).

## Governança

Regra que vive só no prompt se perde. Ponha no repositório, e prefira o que o CI verifica ao que o agente precisa lembrar.

**`AGENTS.md` / `CLAUDE.md`**:

```markdown
## Testes E2E
- E2E gerado durante a tarefa vai em `e2e/.scratch/` e é descartável.
- Antes de criar teste, consulte `e2e/JORNADAS.md` e atualize o que já existe.
- Só entra no gate com prova de vermelho descrita no PR.
- Ao reparar, não troque valor esperado nem pule teste sem aprovação.
```

**`e2e/JORNADAS.md`** liga código a teste. É o que permite selecionar por jornada:

```markdown
| Jornada | Caminhos | Teste | Camada | Dono | Se quebrar |
|---|---|---|---|---|---|
| Pagar pedido | `src/checkout/**`, `services/payment/**` | `journeys/checkout.spec.ts` | smoke | time-pagamentos | cobrança errada, irreversível |
```

O agente propõe mudanças nesse arquivo por PR, a partir de rotas, analytics e incidentes. Humano aprova; use `CODEOWNERS`.

**Bug que chegou em produção** sempre ganha teste de regressão, sem perguntar, na camada mais baixa que o reproduz. Só ocupa vaga no gate E2E se nenhuma outra camada reproduzir.

**Faxina mensal** por tarefa agendada, que abre PR e não apaga direto. Procure: jornada sem teste, teste sem jornada, dois testes que falham juntos, quarentena vencida, flag já removida. Nunca ter falhado não basta para apagar: refaça a prova de vermelho antes.

## Feature flags

- Injete o estado por teste (cookie, header ou provider em memória). Ler do serviço remoto faz o teste mudar de resultado sem commit.
- O override por cookie ou header só pode funcionar fora de produção ou com assinatura, ou qualquer usuário liga a flag.
- No gate, teste duas configurações: a que **vai** para produção e o **fallback** com a flag desligada. Combinações vão para o nightly, e só entre flags que interagem.
- Crie a tarefa de remoção junto com a flag. Ao remover a flag, apague os testes do lado morto.

## Features com LLM

Separe duas perguntas: "o produto funciona em volta do modelo?" é E2E; "a resposta é boa?" é eval.

- **E2E**: troque o modelo por um dublê **onde a chamada acontece**. `page.route` só intercepta o browser; se o backend chama o modelo, o dublê fica no backend.
- Cubra o que o modelo real faz de ruim: streaming interrompido, timeout, limite de uso, recusa, JSON inválido e resposta vazia.
- Verifique estrutura e efeito (cartão renderizado, ferramenta chamada, confirmação antes de ação irreversível), não o texto.
- **Evals** ficam em esteira própria: várias tentativas por caso e taxa de aprovação comparada à linha de base. Rode a cada mudança de prompt, modelo ou ferramenta.
- Mantenha no nightly uma jornada com o modelo real para detectar quebra de contrato do provedor.

## Origem

Parte do artigo [Tirando o máximo proveito de testes E2E na era da IA](https://www.techleads.club/c/blog/tirando-o-maximo-proveito-de-testes-e2e-na-era-da-ia) (Tech Leads Club), ampliado e corrigido com as fontes em [`references/evidencias.md`](references/evidencias.md).
