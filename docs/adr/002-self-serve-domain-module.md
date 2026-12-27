# ADR-002: Self-Serve Domain Onboarding via Reusable Terraform Module

## Status
Accepted

## Context
One of the core pillars of Data Mesh is a **Self-Serve Data Platform**. If platform engineers manually provision networking, private endpoints, and logging for every new business domain, the central team becomes a bottleneck.

## Decision
Encapsulate all domain-level infrastructure (Resource Group, Spoke VNet, Hub peering, Private DNS linking, ADLS Gen2 with Private Endpoint, and Diagnostic Settings) inside a single reusable Terraform module (`infra/modules/data-domain`) instantiated via `for_each = var.data_domains`.

## Rationale
- **Fast Onboarding:** Adding a new domain (e.g., `marketing` or `logistics`) requires adding a single map entry in `terraform.tfvars` via a Pull Request.
- **Consistency by Default:** Every domain automatically inherits Zero-Trust defaults (`public_network_access_enabled = false`, `shared_access_key_enabled = false`, TLS 1.2) and central telemetry.
- **Scale Path:** In a larger enterprise, each domain block maps 1:1 to a dedicated Azure Subscription under a `Landing Zones / Data` Management Group (Subscription Democratization).

## Consequences
- Non-overlapping CIDR ranges must be coordinated in `terraform.tfvars` (or via an IPAM tool) before merging a new domain PR.
- Because `public_network_access_enabled = false`, data-plane operations (such as creating ADLS filesystems or uploading data) must run from a CI/CD runner or compute resource inside the peered VNet.
