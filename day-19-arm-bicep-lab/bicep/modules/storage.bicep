@description('Azure region for the Storage Account')
param location string

@description('Name of the Storage Account')
param storageAccountName string

@description('Deployment environment')
param environment string = 'dev'

var storageSku = 'Standard_LRS'

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location

  sku: {
    name: storageSku
  }

  kind: 'StorageV2'

  tags: {
    environment: environment
    project: 'day19-arm-bicep-lab'
  }

  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

output accountName string = storageAccount.name
output accountId string = storageAccount.id
