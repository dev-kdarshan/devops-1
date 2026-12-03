terraform {
  required_version = ">= 1.9.8, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# azurerm 4.x needs the subscription ID. It is read from the ARM_SUBSCRIPTION_ID
# environment variable (set by the pipeline; set it yourself when running locally).
provider "azurerm" {
  features {}
}
