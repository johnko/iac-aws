#!/usr/bin/env bash
set -euxo pipefail

# Import existing AWSAdministratorAccess permission set
# Get the SSO instance ARN first:
# SSO_INSTANCE_ARN=$(aws sso-admin list-instances --query 'Instances[0].InstanceArn' --output text)
# terraform import aws_ssoadmin_permission_set.AWSAdministratorAccess "arn:aws:sso:::permissionSet/${SSO_INSTANCE_ARN}/ps-<permission-set-id>"
