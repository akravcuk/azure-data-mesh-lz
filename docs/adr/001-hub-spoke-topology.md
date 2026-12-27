# ADR-001: Hub-and-Spoke Network Topology over Azure Virtual WAN

## Status
Accepted

## Context
A Data Mesh architecture requires multiple isolated domain environments (`sales`, `finance`, etc.) that share central platform services (Private DNS, logging, and eventually on-premises connectivity or egress firewalling). Azure offers two primary topologies: traditional **Hub-and-Spoke** and **Azure Virtual WAN (vWAN)**.

## Decision
Use a traditional **Hub-and-Spoke** topology built on standard Azure Virtual Networks (`azurerm_virtual_network`) connected via bidirectional **VNet Peering**, with centralized **Private DNS Zones** in the Hub.

## Rationale
- **Simplicity & Control:** Full control over routing tables (UDRs), peering flags, and subnet layout without the abstraction overhead of vWAN.
- **Cost:** Zero baseline cost for standard VNets compared to vWAN managed hubs.
- **Right-sized:** vWAN is justified for global multi-region enterprises with dozens of branch offices and automated SD-WAN transit; a standard Hub-and-Spoke fits most single-region or dual-region data platforms.

## Consequences
- VNet Peering is **non-transitive**: Domain A (`sales`) cannot directly reach Domain B (`finance`) through the Hub without adding an NVA / Azure Firewall and UDRs in the Hub. This is actually desirable by default because it enforces domain isolation until cross-domain access is explicitly approved.
