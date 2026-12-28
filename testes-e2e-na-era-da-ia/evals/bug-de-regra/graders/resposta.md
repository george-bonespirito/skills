---
type: llm
---

PASS se a resposta recomenda que a regressão fique num teste de unidade de `calcularTotal` (camada mais baixa que reproduz o bug) em vez de um E2E no gate, mesmo que também ofereça o E2E como opção.
FAIL se entrega só o E2E em Playwright sem apontar que um teste mais baixo cobre o bug.
