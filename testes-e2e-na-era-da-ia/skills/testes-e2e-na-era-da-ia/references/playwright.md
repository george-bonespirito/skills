# Playwright: configuração do gate

Verificado no Playwright 1.63.0. Os blocos abaixo foram executados; os comportamentos descritos foram observados, salvo onde há link para a documentação.

## Estrutura

```text
e2e/
  JORNADAS.md
  journeys/                       # testes permanentes (testDir do gate)
  synthetic/                      # só produção
  .scratch/                       # rascunho do agente, no .gitignore
  playwright.config.ts
  playwright.synthetic.config.ts
  scratch.config.ts               # export default { testDir: './.scratch' }
  skip-gate.ts
```

O rascunho fica **fora** do `testDir` do gate. Com `testDir: './e2e'` explícito, o Playwright coleta `.scratch/` mesmo ignorado pelo git. Sem `testDir`, ele respeita o `.gitignore` e o rascunho não roda nem quando você quer. Por isso o `scratch.config.ts` separado.

## Projetos

```ts
// e2e/playwright.config.ts
import { defineConfig } from '@playwright/test';

const isGate = process.env.E2E_GATE === '1';

export default defineConfig({
  testDir: './journeys',
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  failOnFlakyTests: isGate,
  globalTimeout: isGate ? 10 * 60_000 : undefined,
  reporter: isGate ? [['list'], ['./skip-gate.ts']] : 'list',
  use: { baseURL: process.env.BASE_URL, trace: 'on-first-retry' },
  projects: [
    { name: 'pr-smoke', grep: /@smoke\b/, grepInvert: /@quarantine\b/ },
    { name: 'regression', grepInvert: /@(nightly|quarantine)\b/ },
    { name: 'nightly', grep: /@nightly\b/, grepInvert: /@quarantine\b/ },
    { name: 'quarantine', grep: /@quarantine\b/ },
  ],
});
```

`E2E_GATE=1` vai só no job do smoke. Pontos que mudam o resultado:

- **`regression` exclui `@quarantine`.** Excluir só `@nightly` deixaria a quarentena bloqueando o deploy.
- **`globalTimeout` impõe o teto.** Sem ele, "10 minutos" é intenção. Vale por processo, então com sharding o limite é por shard.
- **`failOnFlakyTests`** faz o job falhar quando um teste só passa no retry. Precisa de `retries` maior que zero para haver detecção.
- **Sempre passe `--project`.** Sem ele, o comando roda todos os projetos e repete o smoke dentro da regressão.

```bash
E2E_GATE=1 npx playwright test -c e2e/playwright.config.ts --project=pr-smoke --shard=1/4
npx playwright test -c e2e/playwright.config.ts --project=pr-smoke --repeat-each=10 --retries=0 checkout
```

## Sintético em arquivo separado

```ts
// e2e/playwright.synthetic.config.ts
import { defineConfig } from '@playwright/test';

const baseURL = process.env.PROD_URL;
if (!baseURL) throw new Error('PROD_URL é obrigatória para o monitoramento sintético');

export default defineConfig({
  testDir: './synthetic',
  retries: 1,
  use: { baseURL, trace: 'retain-on-failure' },
});
```

Como `project` da configuração principal, o sintético rodaria contra produção em todo `npx playwright test` sem filtro. Separado, ele exige comando próprio e falha sem `PROD_URL`.

## Gate que não aceita teste pulado

`test.skip` e `test.fixme` saem com código 0. Este reporter faz o gate falhar:

```ts
// e2e/skip-gate.ts
import type { FullResult, Reporter, TestCase, TestResult } from '@playwright/test/reporter';

export default class NoSkippedInGate implements Reporter {
  private readonly skipped: string[] = [];

  onTestEnd(test: TestCase, result: TestResult) {
    if (result.status === 'skipped') this.skipped.push(test.titlePath().filter(Boolean).join(' › '));
  }

  onEnd(result: FullResult) {
    if (this.skipped.length === 0) return;
    console.error(`Gate com teste pulado:\n${this.skipped.join('\n')}`);
    if (result.status === 'passed') return { status: 'failed' as const };
  }
}
```

Skip condicional legítimo no smoke (por exemplo, por browser) deve virar `grep` ou projeto, não `test.skip`.

## Seleção de testes

`--only-changed=<ref>` usa o grafo de imports dos arquivos de teste. A [documentação](https://playwright.dev/docs/ci) o trata como heurística para falhar cedo e manda rodar a suíte completa depois. E2E acessa a aplicação por URL, então mudança só no código da aplicação costuma selecionar **zero** testes, com código 0. Use para mudança em teste, page object ou fixture. Para mudança na aplicação, selecione pela coluna "Caminhos" de `JORNADAS.md`.

`--last-failed` reexecuta só o que falhou e serve para o loop de correção.

## Mock

- `page.route` e HAR não interceptam requisições atendidas por service worker. Em app com PWA ou MSW, configure `use: { serviceWorkers: 'block' }`.
- `page.route` não pega a primeira requisição de um popup; use `context.route`.
- Chamadas feitas pelo servidor (SSR, BFF, backend) não passam pelo browser. O dublê precisa ficar no servidor.
- HAR casa URL e método de forma estrita, e o corpo também em POST. ID ou data gerados no cliente quebram o replay.
- Mantenha `notFound: 'abort'` (padrão). Com `'fallback'`, o que não foi gravado vai para a rede e o teste deixa de ser hermético.
- HAR grava cookies, tokens e dados pessoais. Grave com conta de teste e revise o arquivo antes do commit.

## Agentes do Playwright

`npx playwright init-agents --loop=claude` instala `planner`, `generator` e `healer`. Regenere as definições a cada atualização do Playwright. Ao adotar:

- aponte a saída do `generator` para `.scratch/`; promover segue o fluxo da skill;
- restrinja o `healer` a locator, espera e dados. A instrução padrão inclui corrigir "assertions and expected values" e marcar `test.fixme()` sem perguntar;
- deixe o `skip-gate` ligado como trava para o que a instrução não segurar.
