## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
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
## ----------------------------------------------------------------------------
##
##  examples/external-updates/main.tf
##
##  Function whose code is deployed outside Terraform.
## ----------------------------------------------------------------------------

# Placeholder package. It is used only when the function is first created.
# After that, deploy real code from the console, the AWS CLI or a pipeline, for example:
#   aws lambda update-function-code --function-name <function_name> --zip-file fileb://app.zip
# Terraform will not detect or revert those updates.
data "archive_file" "placeholder" {
  type        = "zip"
  output_path = "${path.module}/placeholder.zip"

  source {
    content  = "exports.handler = async () => ({ statusCode: 200, body: 'placeholder' });\n"
    filename = "handler.js"
  }
}

module "lambda" {
  source = "../.."

  # Set at first creation. Changing it later destroys and recreates the function.
  ignore_external_function_updates = true

  filename      = data.archive_file.placeholder.output_path
  function_name = var.function_name
  handler       = var.handler
  runtime       = var.runtime

  context = module.context.self
}
