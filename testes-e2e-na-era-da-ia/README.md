# testes-e2e-na-era-da-ia

Skill para agentes de IA: ao planejar, estruturar, revisar ou configurar suítes de testes E2E (especialmente com Playwright) em projetos com agentes, separe o loop local do gate do CI, classifique o tipo de teste, distribua fluxos em camadas, codifique regras de commit/descarte, controle flakes e trate feature flags e features com LLM.

## O que tem dentro

```
skills/testes-e2e-na-era-da-ia/
  SKILL.md   princípio central, camadas no CI, governança para agentes, review/flakes, Playwright, feature flags e LLM
```

## Instalação

```text
/plugin marketplace add https://github.com/george-bonespirito/skills
/plugin install testes-e2e-na-era-da-ia@torgge-skills
```

## Requisitos

- Projeto com suíte E2E (Playwright ou equivalente) e pipeline de CI
- Agente que possa ler/editar testes, tags, `playwright.config` e regras do repositório (`CLAUDE.md` / `AGENTS.md`)

## Licença

MIT — veja [LICENSE](LICENSE).
