---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Nosso teste Playwright de checkout falha mais ou menos 1 em cada 10 vezes no CI do PR, mas com `retries: 2` acaba passando e o pipeline fica verde. Dá pra deixar assim?
