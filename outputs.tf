## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
## Copyright 2021-2022 Cloud Posse, LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
##
## Modified from upstream terraform-aws-lambda-function (https://github.com/cloudposse/terraform-aws-lambda-function) by Raring Group LLC.
## ----------------------------------------------------------------------------

output "arn" {
  description = "ARN of the lambda function"
  value       = local.enabled ? local.function.arn : null
}

output "invoke_arn" {
  description = "Invoke ARN of the lambda function"
  value       = local.enabled ? local.function.invoke_arn : null
}

output "function_name" {
  description = "Function Name of the lambda function"
  value       = local.enabled ? local.function.function_name : null
}

output "qualified_arn" {
  description = "ARN identifying your Lambda Function Version (if versioning is enabled via publish = true)"
  value       = local.enabled ? local.function.qualified_arn : null
}

output "role_arn" {
  description = "ARN of the lambda function IAM Role"
  value       = local.enabled ? aws_iam_role.this[0].arn : null
}

output "role_name" {
  description = "The Name of the lambda function IAM Role"
  value       = local.enabled ? aws_iam_role.this[0].name : null
}

output "cloudwatch_log_group" {
  description = "The Name of the lambda function's log group"
  value       = local.enabled ? aws_cloudwatch_log_group.this[0].name : null
}

output "cloudwatch_log_group_name" {
  description = "The Name of the lambda function's log group (same value as `cloudwatch_log_group`, named as in upstream cloudposse/terraform-aws-lambda-function)"
  value       = local.enabled ? aws_cloudwatch_log_group.this[0].name : null
}
