# ADR-003: Audit-First Federated Computational Governance

## Status
Accepted

## Context
Data Mesh decentralizes data ownership to domain teams, which increases the risk of shadow IT, non-compliant regions (GDPR), or publicly exposed storage accounts.

## Decision
Implement **Federated Computational Governance** using **Azure Policy** assigned at the Subscription (or Management Group) scope inside `data-management-zone`:
1. **Allowed Locations** (`westeurope`, `northeurope`) — enforced immediately for GDPR compliance.
2. **Disable Public Network Access on Storage Accounts** — initially deployed with `enforce = false` (Audit mode).

## Rationale
- **Safety:** Rolling out restrictive policies in `Audit` mode first reveals non-compliant resources without breaking active pipelines or blocking teams unexpectedly.
- **Automated Guardrails:** Governance is enforced as code (computational) rather than manual review boards.

## Consequences
- Platform engineers review Azure Policy compliance reports before switching `enforce = true` (Deny mode).
- As the platform matures, additional policies (e.g., require `domain` and `owner` tags, enforce Customer-Managed Keys) can be added to the same module.
