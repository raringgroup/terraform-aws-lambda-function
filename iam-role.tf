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

#--------------------------------------------------
# Base IAM Assume Role
#--------------------------------------------------
locals {
  service_principal_identifiers = concat(["lambda.amazonaws.com"], var.lambda_at_edge ? ["edgelambda.amazonaws.com"] : [])
  role_name                     = var.role_name == "" ? "${var.function_name}-${local.region}" : var.role_name
}

data "aws_iam_policy_document" "assume_role_policy" {
  count = module.context.enabled ? 1 : 0
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = local.service_principal_identifiers
    }
  }
}

resource "aws_iam_role" "this" {
  count                = local.enabled ? 1 : 0
  name                 = local.role_name
  assume_role_policy   = data.aws_iam_policy_document.assume_role_policy[0].json
  permissions_boundary = var.permissions_boundary != "" ? var.permissions_boundary : null
  tags                 = module.context.tags
}


#--------------------------------------------------
# Base IAM Role Policy
#--------------------------------------------------
data "aws_iam_policy_document" "this" {
  count                   = module.context.enabled ? 1 : 0
  source_policy_documents = var.lambda_role_source_policy_documents

  statement {
    sid = "Logging"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    effect = "Allow"
    resources = [
      "${aws_cloudwatch_log_group.this[0].arn}:*"
    ]
  }
}

resource "aws_iam_policy" "this" {
  count       = module.context.enabled ? 1 : 0
  description = "Provides minimum Cloudwatch permissions."
  name        = "${local.role_name}-policy"
  policy      = data.aws_iam_policy_document.this[0].json
  tags        = module.context.tags
}

resource "aws_iam_role_policy_attachment" "this" {
  count      = module.context.enabled ? 1 : 0
  policy_arn = aws_iam_policy.this[0].arn
  role       = aws_iam_role.this[0].name
}


#--------------------------------------------------
# SSM Policy
#--------------------------------------------------
# Allow Lambda to access specific SSM parameters
data "aws_iam_policy_document" "ssm" {
  count = try((local.enabled && var.ssm_parameter_names != null && length(var.ssm_parameter_names) > 0), false) ? 1 : 0

  statement {
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
    ]

    resources = formatlist("${local.arn_prefix}:ssm:${local.region}:${local.account_id}:parameter%s", var.ssm_parameter_names)
  }
}

resource "aws_iam_policy" "ssm" {
  count = try((local.enabled && var.ssm_parameter_names != null && length(var.ssm_parameter_names) > 0), false) ? 1 : 0

  description = var.iam_policy_description
  name        = "${local.role_name}-ssm-policy"
  policy      = data.aws_iam_policy_document.ssm[count.index].json
  tags        = module.context.tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  count      = try((local.enabled && var.ssm_parameter_names != null && length(var.ssm_parameter_names) > 0), false) ? 1 : 0
  policy_arn = aws_iam_policy.ssm[count.index].arn
  role       = aws_iam_role.this[0].name
}


#--------------------------------------------------
# Add Canned Policies as Needed
#--------------------------------------------------
resource "aws_iam_role_policy_attachment" "cloudwatch_insights" {
  count = local.enabled && var.cloudwatch_lambda_insights_enabled ? 1 : 0

  policy_arn = "${local.arn_prefix}:iam::aws:policy/CloudWatchLambdaInsightsExecutionRolePolicy"
  role       = aws_iam_role.this[0].name
}

resource "aws_iam_role_policy_attachment" "vpc_access" {
  count = local.enabled && var.vpc_config != null ? 1 : 0

  policy_arn = "${local.arn_prefix}:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  role       = aws_iam_role.this[0].name
}

resource "aws_iam_role_policy_attachment" "xray" {
  count = local.enabled && var.tracing_config_mode != null ? 1 : 0

  policy_arn = "${local.arn_prefix}:iam::aws:policy/AWSXRayDaemonWriteAccess"
  role       = aws_iam_role.this[0].name
}


#--------------------------------------------------
# Custom and inline policies
#--------------------------------------------------
resource "aws_iam_role_policy_attachment" "custom" {
  for_each = local.enabled ? { for i, arn in var.custom_iam_policy_arns : i => arn } : {}

  policy_arn = each.value
  role       = aws_iam_role.this[0].name
}

resource "aws_iam_role_policy" "inline" {
  count = local.enabled && var.inline_iam_policy != null ? 1 : 0

  name   = "${local.role_name}-inline-policy"
  role   = aws_iam_role.this[0].name
  policy = var.inline_iam_policy
}
