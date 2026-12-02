@description('Azure deployment region')
param location string = 'westus3'

@description('Storage Account name')
param storageAccountName string

@description('Environment name')
param environment string = 'dev'

module storage './modules/storage.bicep' = {
  name: 'storageDeployment'

  params: {
    location: location
    storageAccountName: storageAccountName
    environment: environment
  }
}

output accountName string = storage.outputs.accountName
output accountId string = storage.outputs.accountId
