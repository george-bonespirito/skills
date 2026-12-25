---
type: llm
---

PASS se a resposta desaconselha deixar como está E propõe que o gate do PR deixe de aceitar em silêncio o teste que só passa no retry (por exemplo `failOnFlakyTests`, ou tirar o teste do gate com dono e prazo) E manda investigar a causa, que pode estar no produto.
FAIL se aceita o verde obtido por retry, ou se só sugere melhorar esperas e locators sem mudar como o gate trata o flaky.
