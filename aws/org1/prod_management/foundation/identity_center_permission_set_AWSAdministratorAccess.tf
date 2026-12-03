# Import existing AWSAdministratorAccess permission set created by AWS Control Tower
# Permission set ID can be found in the IAM role name: AWSReservedSSO_AWSAdministratorAccess_<id>
# Import format: "<instance_arn>,<permission_set_arn>"
# Example: "arn:aws:sso:::instance/ssoins-1234567890abcdef,arn:aws:sso:::permissionSet/ssoins-1234567890abcdef/ps-ef77d6f6792a9956"
#
# To find the instance ARN, run:
#   aws sso-admin list-instances --region us-east-1
#
# Then uncomment and update the import block below before running: terraform plan

# import {
#   to = aws_ssoadmin_permission_set.AWSAdministratorAccess
#   id = "arn:aws:sso:::instance/ssoins-<instance_id>,arn:aws:sso:::permissionSet/ssoins-<instance_id>/ps-ef77d6f6792a9956"
# }

resource "aws_ssoadmin_permission_set" "AWSAdministratorAccess" {
  name         = "AWSAdministratorAccess"
  description  = "Provides full access to AWS services and resources."
  instance_arn = tolist(data.aws_ssoadmin_instances.sso.arns)[0]
}

resource "aws_ssoadmin_managed_policy_attachments_exclusive" "AWSAdministratorAccess" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.sso.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.AWSAdministratorAccess.arn

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AdministratorAccess",
  ]
}

# Additional explicit Cost Explorer permissions
resource "aws_ssoadmin_permission_set_inline_policy" "AWSAdministratorAccess" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.sso.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.AWSAdministratorAccess.arn
  inline_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "CostExplorerPermissions",
        "Effect" : "Allow",
        "Action" : [
          "ce:GetCostAndUsage",
          "ce:GetCostAndUsageWithResources",
          "ce:GetCostCategories",
          "ce:GetCostForecast",
          "ce:GetDimensionValues",
          "ce:GetReservationCoverage",
          "ce:GetReservationPurchaseRecommendation",
          "ce:GetReservationUtilization",
          "ce:GetRightsizingRecommendation",
          "ce:GetSavingsPlansCoverage",
          "ce:GetSavingsPlansPurchaseRecommendation",
          "ce:GetSavingsPlansUtilization",
          "ce:GetSavingsPlansUtilizationDetails",
          "ce:GetTags",
          "ce:GetUsageForecast",
          "ce:ListCostAllocationTags",
          "ce:ListCostCategoryDefinitions",
          "ce:ListSavingsPlansPurchaseRecommendationsGeneration",
          "ce:ListTagsForResource",
          "ce:DescribeCostCategoryDefinition",
          "ce:DescribeReport",
          "ce:DescribeRightsizingRecommendations",
          "ce:DescribeSavingsPlansCoverage",
          "ce:DescribeSavingsPlansUtilization",
          "ce:DescribeSavingsPlansUtilizationDetails",
        ],
        "Resource" : "*"
      }
    ]
  })
}

resource "aws_identitystore_group" "AWSAdmins" {
  display_name      = "AWSAdmins"
  identity_store_id = tolist(data.aws_ssoadmin_instances.sso.identity_store_ids)[0]
}

resource "aws_ssoadmin_account_assignment" "AWSAdministratorAccess" {
  for_each = {
    "management" = data.aws_organizations_account.management
  }

  instance_arn       = tolist(data.aws_ssoadmin_instances.sso.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.AWSAdministratorAccess.arn

  principal_id   = aws_identitystore_group.AWSAdmins.group_id
  principal_type = "GROUP"

  target_id   = each.value.id
  target_type = "AWS_ACCOUNT"
}
