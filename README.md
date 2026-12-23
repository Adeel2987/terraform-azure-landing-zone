# terraform-azure-landing-zone

A small, secure-by-default **Azure landing zone** written in Terraform: segmented networking, private Key Vault, centralised logging and a sample App Service that reads secrets through its managed identity.

> This is a **reference / demo project** for my portfolio. It shows how I structure Terraform for Azure; it is not a copy of any client environment.

![terraform-ci](https://github.com/Adeel2987/terraform-azure-landing-zone/actions/workflows/terraform-ci.yml/badge.svg)

## Architecture

![Architecture diagram](docs/architecture.png)

<details>
<summary>Same diagram as Mermaid (renders on GitHub)</summary>

```mermaid
flowchart LR
  subgraph RG_NET[rg-network]
    VNET[VNet 10.10.0.0/16]
    S1[snet-app-integration<br/>delegated to Microsoft.Web]
    S2[snet-private-endpoints]
    S3[snet-management]
    DNS[Private DNS zone<br/>privatelink.vaultcore.azure.net]
    VNET --- S1 & S2 & S3
  end
  subgraph RG_SEC[rg-security]
    KV[Key Vault<br/>RBAC · public access off]
    PE[Private endpoint]
  end
  subgraph RG_APP[rg-app]
    ASP[App Service plan]
    APP[Linux Web App<br/>managed identity · HTTPS only · TLS 1.2]
    AI[Application Insights]
  end
  subgraph RG_MON[rg-monitoring]
    LAW[Log Analytics workspace]
  end
  APP -- VNet integration --> S1
  PE --> S2
  PE --> KV
  DNS -.resolves.-> PE
  APP -- Key Vault Secrets User --> KV
  APP --> AI --> LAW
  KV -. audit logs .-> LAW
  S1 & S2 & S3 -. NSG logs .-> LAW
```

</details>

## What it builds

| Area | Resources | Security / ops decisions |
|---|---|---|
| Resource groups | `rg-<project>-<env>-network / security / monitoring / app` | Separate RGs so RBAC and lifecycle can differ per area |
| Network | VNet, 3 subnets, one NSG per subnet | Internet inbound denied on every subnet; SSH/RDP to management only from listed CIDRs; App Service subnet delegated |
| Key Vault | Key Vault, private endpoint, private DNS zone + VNet link | RBAC authorisation (no access policies), public network access disabled, soft delete 90 days, purge protection in prod |
| App | Linux App Service plan, Web App, Application Insights | System-assigned managed identity with *Key Vault Secrets User*; HTTPS only, TLS 1.2, FTPS off, all outbound routed through the VNet |
| Monitoring | Log Analytics workspace | Diagnostic settings on Key Vault, NSGs and the Web App send logs to one workspace |

## Layout

```
.
├── main.tf / variables.tf / outputs.tf / providers.tf / versions.tf
├── backend.tf.example                 # azurerm remote state
├── environments/
│   ├── dev.tfvars   prod.tfvars       # per-environment sizing and CIDRs
│   └── dev.backend.hcl.example
├── modules/
│   ├── network/      # VNet, subnets, NSGs, NSG diagnostics
│   ├── keyvault/     # Key Vault, RBAC, private endpoint, private DNS
│   ├── app/          # App Service plan, Web App, App Insights, role assignment
│   └── monitoring/   # Log Analytics workspace
└── .github/workflows/terraform-ci.yml # fmt, validate, tflint, checkov on every push/PR
```

## Usage

```bash
az login
export TF_VAR_subscription_id="<subscription-id>"

# optional: remote state
cp backend.tf.example backend.tf
cp environments/dev.backend.hcl.example environments/dev.backend.hcl   # fill in storage account

terraform init            # or: make init ENV=dev
terraform plan  -var-file=environments/dev.tfvars -out=dev.tfplan
terraform apply dev.tfplan
```

`make check` runs `terraform fmt`, `terraform validate` and `tflint` locally.

## Design notes

- **Environments by tfvars, not copies of code.** `dev` uses a B1 plan and 30-day log retention; `prod` uses P1v3, 90-day retention, purge protection and its own address space.
- **No secrets in code or app settings.** The web app gets the Key Vault URI only; it authenticates with its managed identity.
- **Private by default.** Key Vault is reachable only through its private endpoint, so secrets must be written from inside the VNet (e.g. a self-hosted agent or jump host in `snet-management`).
- **CI before apply.** The pipeline checks formatting, validates, lints with the azurerm ruleset and runs a Checkov security scan. Apply is intentionally manual.

## Possible next steps

- Hub-and-spoke with Azure Firewall and a VPN gateway
- Azure Policy assignments (allowed locations, required tags)
- Recovery Services vault and backup policies
- OIDC-based `terraform apply` from GitHub Actions with environment approvals

---
Author: [Muhammad Adeel Anwar Shaikh](https://adeel2987.github.io) · Cloud & DevOps Engineer
