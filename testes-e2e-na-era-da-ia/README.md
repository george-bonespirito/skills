# testes-e2e-na-era-da-ia

Skill para agentes de IA: ao planejar, estruturar, revisar ou configurar suítes de testes E2E (especialmente com Playwright) em projetos com agentes, separe o loop local do gate do CI, classifique o tipo de teste, distribua fluxos em camadas, codifique regras de commit/descarte, controle flakes e trate feature flags e features com LLM.

## O que tem dentro

```
skills/testes-e2e-na-era-da-ia/
  SKILL.md                    fluxo do rascunho ao gate, camadas, review, reparo e flake, governança, flags e LLM
  references/playwright.md    configuração executada do gate, reporter contra teste pulado, mock e agentes
  references/evidencias.md    fonte e força de cada regra: estudo, documentação, prática ou heurística
```

## Instalação

```text
/plugin marketplace add https://github.com/george-bonespirito/skills
/plugin install testes-e2e-na-era-da-ia@torgge-skills
```

## Requisitos

- Projeto com suíte E2E (Playwright ou equivalente) e pipeline de CI
- Agente que possa ler/editar testes, tags, `playwright.config` e regras do repositório (`CLAUDE.md` / `AGENTS.md`)

## Avaliar a skill

`evals/` traz sete pedidos reais: seis em que a skill deve agir e um sem relação, em que não deve. Cada um roda com e sem o plugin, para medir a diferença. Precisa do Claude Code logado e consome o seu plano.

```bash
claude plugin eval . --scaffold --no-publish --judge-model sonnet --allow-tools Edit Write --disallow-tools Agent
```

## Licença

MIT — veja [LICENSE](LICENSE).
