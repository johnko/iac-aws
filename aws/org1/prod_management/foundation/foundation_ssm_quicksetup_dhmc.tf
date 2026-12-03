# SSM Quick Setup Configuration Manager - Default Host Management (DHMC)
# This configuration manager is deployed in the management account to manage
# Default Host Management across all organization accounts.

locals {
  quicksetup_target_regions = "us-east-2,us-east-1,us-west-2,ca-central-1,ca-west-1"

  # All organization account IDs for TargetAccounts (excluding the management account)
  # The management account cannot be a target account for DHMC Quick Setup
  quicksetup_target_accounts_list = [
    for acc_id in keys(local.all_aws_account_ids) : trimspace(acc_id)
    if trimspace(acc_id) != "" && trimspace(acc_id) != data.aws_caller_identity.current.account_id
  ]
  quicksetup_target_accounts = join(",", local.quicksetup_target_accounts_list)
}

# Configuration Manager for Default Host Management (DHMC)
resource "aws_ssmquicksetup_configuration_manager" "dhmc" {
  name        = "SSM-Quick-Setup-DHMC-Terraform"
  description = "Default Host Management Configuration managed by Terraform"

  configuration_definition {
    type = "AWSQuickSetupType-DHMC"

    parameters = {
      "UpdateSsmAgent" = "true"
      "TargetAccounts" = local.quicksetup_target_accounts
      "TargetRegions"  = local.quicksetup_target_regions
    }
  }

  tags = {
    Terraform  = "true"
    ManagedBy  = "Terraform"
    QuickSetup = "DHMC"
  }
}
