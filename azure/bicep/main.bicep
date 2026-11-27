// Local IaC template recorded for the project.
// Defines the VNet, workload subnet and associated NSG only.
// No live Azure deployment was performed as part of this lab.

param location string = resourceGroup().location
param vnetName string = 'vnet-iaas-prod'
param nsgName string = 'nsg-iaas-prod'
param addressPrefix string = '10.20.0.0/16'
param subnetPrefix string = '10.20.0.0/24'

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: nsgName
  location: location
  properties: {
    // Deliberately empty in the recorded project template.
    // No custom inbound or outbound rules were configured or tested.
    securityRules: []
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressPrefix
      ]
    }
    subnets: [
      {
        name: 'snet-workload'
        properties: {
          addressPrefix: subnetPrefix
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

output virtualNetworkId string = vnet.id
output networkSecurityGroupId string = nsg.id
