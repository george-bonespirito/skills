---
name: "Testes E2E na Era da IA"
description: "Use ao planejar, estruturar, revisar ou configurar suítes de testes E2E (especialmente com Playwright) em projetos com agentes de IA, definindo camadas no CI, regras de commit/descarte para agentes, feature flags, quarentena de flakes e testes de features com LLM."
---
# Testes E2E na Era da IA

Guia prático para organizar, curar e governar suítes de testes E2E (especialmente com Playwright) em times que usam agentes de IA. Baseado no artigo [Tirando o máximo proveito de testes E2E na era da IA](https://www.techleads.club/c/blog/tirando-o-maximo-proveito-de-testes-e2e-na-era-da-ia) (Tech Leads club).

## Princípio central

Com agentes de IA, **escrever** testes E2E ficou barato, mas **rodar e manter** continua custando o mesmo (tempo de CI e risco de flake). Separe sempre:

- **Loop do agente**: vale tudo para validar o trabalho localmente, rodando apenas o que mudou (`--only-changed`).
- **Gate do CI**: pequeno, curado e mantido pelo time. A maioria dos testes gerados por IA é andaime descartável.

## 1. Classifique o tipo de teste antes de manter

Separe os dois tipos de teste de browser:

1. **Browser com backend mockado** (`page.route` ou HAR gravado): rápido, determinístico, escala bem.
2. **E2E full stack** (contra ambiente rodando): pega problemas reais de integração, mas é lento e falha por motivos externos ao código.

Sempre que um teste full stack não precisar validar integração real, rebaixe para browser mockado ou para teste de componente, API ou contrato.

## 2. Distribua os fluxos em camadas no CI

Decida a camada de cada fluxo com base em **quanto custa um bug escapar** e **quão rápido é o rollback em produção** (quanto mais rápido o rollback, menos gate antes do merge):

| Camada | Escopo | Bloqueia? | Regra |
| --- | --- | --- | --- |
| **PR (smoke)** | Jornadas críticas, mockado quando possível | Sim (merge) | Orçamento fixo de no máximo 10 min |
| **Merge na `main`** | Regressão completa contra staging | Sim (deploy) | Validação full stack pré-deploy |
| **Nightly** | Outros browsers, mobile, variantes de feature flag | Não | Tem dono e prazo para corrigir falhas |
| **Produção (synthetic)** | 5 a 10 jornadas principais | Não | Monitoramento sintético que alerta o plantão |

## 3. Configure governança para agentes no repositório

Não dependa de explicar em toda tarefa quais testes commitar. Codifique as regras no repositório:

1. **Regra no `CLAUDE.md` / `AGENTS.md`**: deixe explícito que, na dúvida, testes E2E gerados pelo agente são descartáveis.
2. **Pasta de rascunho no `.gitignore`**: direcione validações temporárias do agente para `e2e/.scratch/` para impedir commits acidentais.
3. **Catálogo de jornadas críticas no repo**: mantenha uma lista de jornadas apontando para o teste que cobre cada uma. Ao alterar um fluxo (ex.: checkout), atualize o teste existente em vez de criar outro. O agente pode propor atualizações nessa lista via PR (a partir de rotas, analytics e incidentes), e o humano aprova.
4. **Regra para bugs de produção**: se a tarefa corrige um bug que chegou em produção, o teste de regressão entra no gate sem precisar perguntar.
5. **Faxina periódica**: agende uma rotina/tarefa que identifique testes flaky, duplicados ou mortos e abra PRs de limpeza.

## 4. Critérios de review e controle de flakes

Todo teste E2E permanente escrito por IA passa por review com estes critérios:

- **Orçamento fixo no PR**: entrou teste novo no smoke? Remova/reclassifique outro ou garanta que continue dentro do limite de tempo.
- **Qualidade do teste**: use locators por `role`, proíba `waitForTimeout` e rejeite cobertura duplicada.
- **Quarentena de flakes**: retry no CI ajuda, mas sozinho apenas esconde instabilidade. Acompanhe testes que só passam no retry e mova-os para quarentena (fora do gate) até alguém corrigir.

## 5. Estrutura prática no Playwright

Marque testes com poucas tags de significado fixo (`@smoke`, `@nightly`, `@synthetic`) e mapeie cada camada para um `project`:

```ts
export default defineConfig({
  projects: [
    { name: 'pr-smoke', grep: /@smoke/ },
    { name: 'regression', grepInvert: /@nightly/ },
    { name: 'nightly', grep: /@nightly/ },
    { name: 'synthetic', grep: /@synthetic/, use: { baseURL: process.env.PROD_URL } },
  ],
});
```

No pipeline, execute o projeto correspondente com sharding, por exemplo:

```bash
npx playwright test --project=pr-smoke --shard=1/4
```

## 6. Feature flags

- **Nunca** leia o estado da flag do serviço remoto durante o teste.
- Injete o estado por teste (cookie, header ou provider em memória).
- Teste o baseline de produção + a flag em rollout no gate; deixe combinações/variantes para o `nightly`.
- Apague os testes da flag assim que ela for removida.

## 7. Features com IA / LLM

Respostas de LLM não são determinísticas:

- **No E2E**: mocke o modelo e valide estrutura, fluxo e comportamento da interface.
- **Qualidade da resposta**: avalie com **evals** em uma esteira separada do E2E.
