# Day 19 — ARM Templates, Bicep & Azure Automation

## Lab Overview

This lab covers Infrastructure as Code (IaC) using ARM JSON templates and Bicep.

### Azure Environment

| Setting | Value |
|---|---|
| Resource Group | `rg-day19-arm-lab` |
| Region | `westus3` |
| ARM Storage Account | `stday19arm8364` |
| Bicep Storage Account | `stday19bicep16551` |
| Deployment Mode | Incremental |

## Project Structure

```text
day-19-arm-bicep-lab/
│
├── README.md
│
├── arm/
│   └── main.json
│
└── bicep/
    ├── main.bicep
    ├── main.json
    │
    └── modules/
        └── storage.bicep
```

---

# 1. Prerequisites

Login to Azure:

```bash
az login
```

Check the active subscription:

```bash
az account show -o table
```

Set the subscription if required:

```bash
az account set \
  --subscription "1075720f-d905-4254-9e05-7d90530f65a0"
```

Verify:

```bash
az account show \
  --query "{name:name,id:id,tenantId:tenantId}" \
  -o json
```

Set lab variables:

```bash
RG="rg-day19-arm-lab"
LOCATION="westus3"

STORAGE_NAME="stday19arm8364"
STORAGE_NAME_BICEP="stday19bicep16551"

ENVIRONMENT="prod"
```

Verify the Resource Group:

```bash
az group show \
  --name "$RG" \
  -o table
```

---

# 2. ARM JSON Deployment

## Validate ARM Template

```bash
az deployment group validate \
  --resource-group "$RG" \
  --template-file arm/main.json \
  --parameters storageAccountName="$STORAGE_NAME" \
  --mode Incremental
```

## What-If

```bash
az deployment group what-if \
  --name deploy-day19-arm-01 \
  --resource-group "$RG" \
  --template-file arm/main.json \
  --parameters storageAccountName="$STORAGE_NAME" \
  --mode Incremental
```

## Deploy ARM Template

```bash
az deployment group create \
  --name deploy-day19-arm-01 \
  --resource-group "$RG" \
  --template-file arm/main.json \
  --parameters storageAccountName="$STORAGE_NAME" \
  --mode Incremental
```

## Verify ARM Storage Account

```bash
az storage account show \
  --name "$STORAGE_NAME" \
  --resource-group "$RG" \
  --query "{name:name,location:location,sku:sku.name,kind:kind}" \
  -o json
```

---

# 3. Bicep Deployment

## Build Bicep

```bash
az bicep build \
  --file bicep/main.bicep \
  --outfile bicep/main.json
```

## Validate Bicep

```bash
az deployment group validate \
  --resource-group "$RG" \
  --template-file bicep/main.bicep \
  --parameters \
    storageAccountName="$STORAGE_NAME_BICEP" \
    location="$LOCATION" \
    environment="$ENVIRONMENT" \
  --mode Incremental
```

## What-If

```bash
az deployment group what-if \
  --name deploy-day19-bicep-03 \
  --resource-group "$RG" \
  --template-file bicep/main.bicep \
  --parameters \
    storageAccountName="$STORAGE_NAME_BICEP" \
    location="$LOCATION" \
    environment="$ENVIRONMENT" \
  --mode Incremental
```

## Deploy Bicep

```bash
az deployment group create \
  --name deploy-day19-bicep-03 \
  --resource-group "$RG" \
  --template-file bicep/main.bicep \
  --parameters \
    storageAccountName="$STORAGE_NAME_BICEP" \
    location="$LOCATION" \
    environment="$ENVIRONMENT" \
  --mode Incremental
```

## Verify Bicep Storage Account

```bash
az storage account show \
  --name "$STORAGE_NAME_BICEP" \
  --resource-group "$RG" \
  --query "{name:name,location:location,sku:sku.name,kind:kind,tags:tags,httpsOnly:enableHttpsTrafficOnly}" \
  -o json
```

Expected tags:

```json
{
  "environment": "prod",
  "project": "day19-arm-bicep-lab"
}
```

---

# 4. Bicep Modules Deployment

The modular deployment uses:

- `main.bicep` — Parent template.
- `modules/storage.bicep` — Child module.

## Compile Parent Template

```bash
az bicep build \
  --file bicep/main.bicep \
  --outfile bicep/main.json
```

## Validate Module Deployment

```bash
az deployment group validate \
  --resource-group "$RG" \
  --template-file bicep/main.bicep \
  --parameters \
    storageAccountName="$STORAGE_NAME_BICEP" \
    location="$LOCATION" \
    environment="$ENVIRONMENT" \
  --mode Incremental
```

## What-If Module Deployment

```bash
az deployment group what-if \
  --name deploy-day19-bicep-modules-01 \
  --resource-group "$RG" \
  --template-file bicep/main.bicep \
  --parameters \
    storageAccountName="$STORAGE_NAME_BICEP" \
    location="$LOCATION" \
    environment="$ENVIRONMENT" \
  --mode Incremental
```

## Deploy Bicep Module

```bash
az deployment group create \
  --name deploy-day19-bicep-modules-01 \
  --resource-group "$RG" \
  --template-file bicep/main.bicep \
  --parameters \
    storageAccountName="$STORAGE_NAME_BICEP" \
    location="$LOCATION" \
    environment="$ENVIRONMENT" \
  --mode Incremental
```

## Verify Module Deployment Outputs

```bash
az deployment group show \
  --name deploy-day19-bicep-modules-01 \
  --resource-group "$RG" \
  --query "{state:properties.provisioningState,outputs:properties.outputs}" \
  -o json
```

Expected outputs:

- `accountName`
- `accountId`

## Inspect Nested Module Deployment

```bash
az deployment group show \
  --name storageDeployment \
  --resource-group "$RG" \
  -o json
```

---

# 5. Deployment History

List all Resource Group deployments:

```bash
az deployment group list \
  --resource-group "$RG" \
  --query "[].{name:name,state:properties.provisioningState,timestamp:properties.timestamp,mode:properties.mode}" \
  -o table
```

Inspect a particular deployment:

```bash
az deployment group show \
  --name deploy-day19-bicep-modules-01 \
  --resource-group "$RG" \
  -o json
```

Inspect deployment errors:

```bash
az deployment group show \
  --name deploy-day19-bicep-modules-01 \
  --resource-group "$RG" \
  --query properties.error \
  -o json
```

---

# 6. Storage Account Inventory

List Storage Accounts in the subscription:

```bash
az storage account list \
  --query "[].{name:name,location:location,resourceGroup:resourceGroup,sku:sku.name}" \
  -o table
```

Inspect the ARM-created account:

```bash
az storage account show \
  --name "$STORAGE_NAME" \
  --resource-group "$RG" \
  -o json
```

Inspect the Bicep-created account:

```bash
az storage account show \
  --name "$STORAGE_NAME_BICEP" \
  --resource-group "$RG" \
  -o json
```

---

# 7. Important Azure CLI Commands

| Command | Purpose |
|---|---|
| `az deployment group validate` | Validate deployment |
| `az deployment group what-if` | Preview changes |
| `az deployment group create` | Deploy ARM/Bicep |
| `az bicep build` | Compile Bicep |
| `az deployment group show` | Inspect deployment |
| `az deployment group list` | Deployment history |
| `az storage account show` | Inspect Storage Account |
| `az storage account list` | List Storage Accounts |
| `az group delete` | Delete Resource Group |

---

# 8. Cleanup

**Warning:** This deletes both lab Storage Accounts and all other resources in the Resource Group.

Check resources first:

```bash
az resource list \
  --resource-group "$RG" \
  -o table
```

Delete the lab Resource Group when all exercises are complete:

```bash
az group delete \
  --name "$RG" \
  --yes \
  --no-wait
```

Verify deletion:

```bash
az group exists \
  --name "$RG"
```

Expected:

```text
false
```
