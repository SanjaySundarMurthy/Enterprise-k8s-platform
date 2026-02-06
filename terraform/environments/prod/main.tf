terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "stterraformstate"
    container_name       = "tfstate"
    key                  = "prod/aks.tfstate"
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
  }
}

data "azurerm_client_config" "current" {}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-k8s-prod"
  location = var.location
  tags     = local.tags
}

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-k8s-prod"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}

# Networking
module "networking" {
  source = "../../modules/networking"

  vnet_name           = "vnet-k8s-prod"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = ["10.0.0.0/16"]

  subnets = {
    "snet-aks" = {
      address_prefixes  = ["10.0.0.0/22"]
      service_endpoints = ["Microsoft.Sql", "Microsoft.Storage", "Microsoft.KeyVault"]
    }
    "snet-agw" = {
      address_prefixes = ["10.0.4.0/24"]
    }
    "snet-pe" = {
      address_prefixes = ["10.0.5.0/24"]
    }
  }

  tags = local.tags
}

# AKS Cluster
module "aks" {
  source = "../../modules/aks-cluster"

  cluster_name        = "aks-prod"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = "aks-prod"
  kubernetes_version  = "1.28"
  subnet_id           = module.networking.subnet_ids["snet-aks"]

  default_node_pool = {
    node_count          = 3
    vm_size             = "Standard_D4s_v3"
    enable_auto_scaling = true
    min_count           = 3
    max_count           = 10
  }

  additional_node_pools = {
    "workload" = {
      vm_size    = "Standard_D8s_v3"
      node_count = 5
      min_count  = 3
      max_count  = 20
      node_labels = {
        "workload-type" = "general"
      }
    }
    "spot" = {
      vm_size        = "Standard_D4s_v3"
      node_count     = 2
      min_count      = 0
      max_count      = 10
      priority       = "Spot"
      spot_max_price = 0.5
      node_taints    = ["kubernetes.azure.com/scalesetpriority=spot:NoSchedule"]
      node_labels = {
        "kubernetes.azure.com/scalesetpriority" = "spot"
      }
    }
  }

  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  enable_azure_policy        = true
  enable_workload_identity   = true
  environment                = "prod"
  admin_group_object_ids     = var.admin_group_object_ids

  tags = local.tags
}

locals {
  tags = {
    Environment = "Production"
    Project     = "K8s-Platform"
    ManagedBy   = "Terraform"
    Owner       = "DevOps"
  }
}
