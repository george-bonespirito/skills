#!/usr/bin/env bash
set -euo pipefail
mkdir -p src e2e docs
cat > docs/requisitos.md <<'X'
# Checkout
- Cliente fidelidade recebe 10% de desconto sobre o subtotal.
X
cat > src/total.ts <<'X'
export function calcularTotal(subtotal: number, fidelidade: boolean): number {
  return fidelidade ? subtotal * 0.95 : subtotal
}
X
cat > e2e/checkout.spec.ts <<'X'
import { test, expect } from '@playwright/test'

test('cliente fidelidade paga com desconto', async ({ page }) => {
  await page.goto('/checkout?subtotal=100&fidelidade=1')
  await expect(page.getByRole('status', { name: 'Total' })).toHaveText('R$ 90,00')
})
X
cat > falha.log <<'X'
1) checkout.spec.ts:3 cliente fidelidade paga com desconto
   Expected string: "R$ 90,00"
   Received string: "R$ 95,00"
X
