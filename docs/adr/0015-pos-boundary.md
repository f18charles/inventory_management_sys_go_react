# 0015. POS boundary: build in-system vs integrate existing register

**Status:** proposed  
**Date:** 2026-12-10  
**Ratify at:** M7 (Sales)  
**Revisit if:** a payment-hardware or multi-till requirement surfaces  
**Review by:** M7

## Context

PRD builds a POS interface in-system (M7). An alternative: integrate with an existing register, making this the ledger of record. Trade-off: external register → fewer peak write loads to manage, but more integration cost and partner dependency.

## Proposal

Build the POS in-system for v1 (the PRD position). This gives full control over checkout UX, offline fallback, barcode-first flow, and immediate stock validation.

## Alternatives considered

- **Integrate an existing register via API** — less peak-write load to manage, more integration overhead + partner lock-in.
- **Both approaches simultaneously** — premature, splits attention.

## Consequences

- **In-system:** You own the full checkout UX, offline fallback, payment recording; peak write volume is your responsibility (handled by 0005's atomic decrement).
- **Integrate:** Fewer writes to manage, but external dependency on the register's API stability and capabilities.

**This is the wrong call when:** a payment-hardware or multi-till requirement appears, suggesting an external register with its own data model.

## Implementation state

N/A — proposed. Implementation will bind to M4 category/product and M5 inventory, with the checkout being the M7 deliverable.

## Related ADRs

0005 (zero-negative stock), 0004 (money handling), 0011 (deferral index)
