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

resource "aws_lambda_permission" "invoke_function" {
  for_each = local.enabled ? { for i, permission in var.invoke_function_permissions : i => permission } : {}

  action        = "lambda:InvokeFunction"
  function_name = local.function.function_name
  principal     = each.value.principal
  source_arn    = each.value.source_arn
}
