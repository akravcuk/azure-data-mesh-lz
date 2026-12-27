# Minimal Azure Data Mesh Landing Zone (Hub-and-Spoke)

A minimal, production-aligned **Azure Data Mesh Landing Zone** implemented in **Terraform**, following the [Microsoft Cloud Adoption Framework (CAF) — Cloud-Scale Analytics](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/scenarios/cloud-scale-analytics/architectures/what-is-data-landing-zone) and Hub-and-Spoke networking pattern.

Designed to demonstrate the **4 core principles of Data Mesh** with the smallest possible footprint — zero unnecessary bloat, zero public storage exposure, and low test cost.

---

## Architecture

```mermaid
flowchart TB
    subgraph Platform["Data Management Landing Zone (Hub / Governance)"]
        Policy["Azure Policy<br/>(EU Regions + Private Storage)"]
        LAW["Log Analytics Workspace<br/>(Central Telemetry)"]
        DNS["Private DNS Zones<br/>(privatelink.dfs / blob)"]
        HubVNet["Hub VNet<br/>10.0.0.0/22"]
    end

    subgraph Sales["Data Domain: Sales (Spoke 1)"]
        SalesVNet["Spoke VNet: 10.1.0.0/22"]
        SalesPE["Private Endpoint (dfs)"]
        SalesADLS["ADLS Gen2 (Sales)<br/>Public Access: OFF<br/>Entra ID RBAC only"]
        SalesVNet --> SalesPE --> SalesADLS
    end

    subgraph Finance["Data Domain: Finance (Spoke 2)"]
        FinVNet["Spoke VNet: 10.2.0.0/22"]
        FinPE["Private Endpoint (dfs)"]
        FinADLS["ADLS Gen2 (Finance)<br/>Public Access: OFF<br/>Entra ID RBAC only"]
        FinVNet --> FinPE --> FinADLS
    end

    HubVNet <-->|"VNet Peering"| SalesVNet
    HubVNet <-->|"VNet Peering"| FinVNet
    DNS -.->|"DNS Resolution"| SalesVNet
    DNS -.->|"DNS Resolution"| FinVNet
    SalesADLS -.->|"Diagnostic Metrics"| LAW
    FinADLS -.->|"Diagnostic Metrics"| LAW
    Policy -.->|"Guardrails"| Sales
    Policy -.->|"Guardrails"| Finance
```

---

## How the 4 Data Mesh Principles Map to This Repo

| Data Mesh Principle | Implementation in This Project |
| :--- | :--- |
| **1. Domain-Oriented Ownership** | Each business domain (`sales`, `finance`) gets an isolated Resource Group, VNet, and ADLS Gen2 storage account tagged with `domain` and `owner`. |
| **2. Data as a Product** | Every domain lake is structured for standard medallion/product zones (`raw`, `curated`, `data-product`) with Entra ID RBAC (`shared_access_key_enabled = false`) for least-privilege cross-domain sharing. |
| **3. Self-Serve Data Platform** | Onboarding a new domain requires adding **5 lines** to `var.data_domains` in `terraform.tfvars`; the reusable `modules/data-domain` module provisions everything automatically. |
| **4. Federated Computational Governance** | Central Azure Policies enforce EU-only regions (`westeurope`, `northeurope`) and audit/block public storage access, while all domains stream telemetry to a single `Log Analytics Workspace`. |

---

## Repository Structure

```text
.
├── .github/workflows/terraform-ci.yml   # Automated fmt, validate, tflint & Trivy security scan
├── docs/adr/                            # Architecture Decision Records (trade-offs & rationale)
│   ├── 001-hub-spoke-topology.md
│   ├── 002-self-serve-domain-module.md
│   └── 003-federated-governance-policy.md
└── infra/
    ├── main.tf                          # Wires Platform Hub + for_each Data Domains
    ├── variables.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    └── modules/
        ├── data-management-zone/        # Hub VNet, Private DNS, Log Analytics, Azure Policy
        └── data-domain/                 # Self-serve Spoke VNet, Peering, ADLS Gen2, Private Endpoint
```

---

## Architecture Decision Records (ADRs)

- [ADR-001: Hub-and-Spoke over Virtual WAN](docs/adr/001-hub-spoke-topology.md)
- [ADR-002: Self-Serve Domain Provisioning via Terraform `for_each`](docs/adr/002-self-serve-domain-module.md)
- [ADR-003: Audit-First Federated Governance with Azure Policy](docs/adr/003-federated-governance-policy.md)

---

## FinOps / Cost Profile

This minimal setup intentionally omits expensive always-on appliances (Azure Firewall ~$900/mo, Microsoft Purview ~$300+/mo, Azure Bastion ~$140/mo) so you can deploy and verify the architecture for pennies:

| Resource | Est. Monthly Cost (West Europe) |
| :--- | :--- |
| Hub & Spoke VNets + Peering | ~$0 – $2 (minimal test traffic) |
| 2x Private DNS Zones | ~$1.00 |
| 2x Private Endpoints (dfs) | ~$14.60 (~$0.01/hr each) |
| 2x ADLS Gen2 (Standard LRS, empty/small) | < $1.00 |
| Log Analytics Workspace (PerGB2018) | < $1.00 (pay per GB ingested) |
| **Total (if left running 24/7)** | **~$18/month** (or **< $0.10** for a 1-hour test + `terraform destroy`) |

> **Production evolution path:** Add Azure Firewall + UDR (`0.0.0.0/0` -> Firewall) in `data-management-zone`, move each domain into its own **Azure Subscription** (Subscription Democratization), and deploy **Microsoft Purview** for automated metadata cataloging.

---

## Quick Start

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars
# Edit project_prefix to a globally unique 3-8 char lowercase string

terraform init
terraform plan
terraform apply

# Tear down after testing to keep costs near $0
terraform destroy
```
