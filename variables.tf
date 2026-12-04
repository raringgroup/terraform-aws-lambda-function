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

variable "architectures" {
  description = <<EOF
    Instruction set architecture for your Lambda function. Valid values are ["x86_64"] and ["arm64"].
    Default is ["x86_64"]. Removing this attribute, function's architecture stay the same.
  EOF
  type        = list(string)
  default     = null
}

variable "cloudwatch_lambda_insights_enabled" {
  description = "Enable CloudWatch Lambda Insights for the Lambda Function."
  type        = bool
  default     = false
}

variable "cloudwatch_logs_retention_in_days" {
  description = <<EOF
  Specifies the number of days you want to retain log events in the specified log group. Possible values are:
  1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653, and 0. If you select 0, the events in the
  log group are always retained and never expire.
  EOF
  type        = number
  default     = null
}

variable "cloudwatch_logs_kms_key_arn" {
  description = "The ARN of the KMS Key to use when encrypting log data."
  type        = string
  default     = null
}

variable "description" {
  description = "Description of what the Lambda Function does."
  default     = null
  type        = string
}

variable "lambda_environment" {
  description = "Environment (e.g. env variables) configuration for the Lambda function enable you to dynamically pass settings to your function code and libraries"
  default     = null
  type = object({
    variables = map(string)
  })
}

variable "filename" {
  description = "The path to the function's deployment package within the local filesystem. If defined, The s3_-prefixed options and image_uri cannot be used."
  default     = null
  type        = string
}

variable "function_name" {
  description = "Unique name for the Lambda Function."
  type        = string
}

variable "ignore_external_function_updates" {
  description = <<EOF
  Ignore changes to the function code made outside Terraform (console, AWS CLI, CodeDeploy or an application pipeline).
  When `true`, the function is created as `aws_lambda_function.external` with `ignore_changes` on `filename`,
  `source_code_hash`, `s3_bucket`, `s3_key`, `s3_object_version` and `image_uri`, so `filename` (or the S3 / image
  source) is used only when the function is first created and later code changes are neither detected nor reverted.
  When `false` (the default), the function is `aws_lambda_function.this` and Terraform manages the code.
  Changing this value on a deployed function destroys and recreates the function, so set it when you first create it.
  EOF
  default     = false
  type        = bool
}

variable "handler" {
  description = "The function entrypoint in your code."
  default     = null
  type        = string
}

variable "image_config" {
  description = <<EOF
  The Lambda OCI [image configurations](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_function#image_config)
  block with three (optional) arguments:
  - *entry_point* - The ENTRYPOINT for the docker image (type `list(string)`).
  - *command* - The CMD for the docker image (type `list(string)`).
  - *working_directory* - The working directory for the docker image (type `string`).
  EOF
  default     = {}
  type        = any
}

variable "image_uri" {
  description = "The ECR image URI containing the function's deployment package. Conflicts with filename, s3_bucket, s3_key, and s3_object_version."
  default     = null
  type        = string
}

variable "kms_key_arn" {
  description = <<EOF
  Amazon Resource Name (ARN) of the AWS Key Management Service (KMS) key that is used to encrypt environment variables.
  If this configuration is not provided when environment variables are in use, AWS Lambda uses a default service key.
  If this configuration is provided when environment variables are not in use, the AWS Lambda API does not save this
  configuration and Terraform will show a perpetual difference of adding the key. To fix the perpetual difference,
  remove this configuration.
  EOF
  default     = ""
  type        = string
}

variable "lambda_at_edge" {
  description = "Enable Lambda@Edge for your Node.js or Python functions. Required trust relationship and publishing of function versions will be configured."
  default     = false
  type        = bool
}

variable "layers" {
  description = "List of Lambda Layer Version ARNs (maximum of 5) to attach to the Lambda Function."
  default     = []
  type        = list(string)
}

variable "memory_size" {
  description = "Amount of memory in MB the Lambda Function can use at runtime."
  default     = 128
  type        = number
}

variable "package_type" {
  description = "The Lambda deployment package type. Valid values are Zip and Image."
  default     = "Zip"
  type        = string
}

variable "publish" {
  description = "Whether to publish creation/change as new Lambda Function Version."
  default     = false
  type        = bool
}

variable "reserved_concurrent_executions" {
  description = "The amount of reserved concurrent executions for this lambda function. A value of 0 disables lambda from being triggered and -1 removes any concurrency limitations."
  default     = -1
  type        = number
}

variable "role_name" {
  description = "The IAM Role name created for the lambda function.  By specifying the name, circular references can be avoided when calling resources requiring the lambda ARN also need the role ARN."
  default     = ""
  type        = string
}

variable "runtime" {
  description = "The runtime environment for the Lambda function you are uploading."
  default     = null
  type        = string
}

variable "s3_bucket" {
  description = <<EOF
  The S3 bucket location containing the function's deployment package. Conflicts with filename and image_uri.
  This bucket must reside in the same AWS region where you are creating the Lambda function.
  EOF
  default     = null
  type        = string
}

variable "s3_key" {
  description = "The S3 key of an object containing the function's deployment package. Conflicts with filename and image_uri."
  default     = null
  type        = string
}

variable "s3_object_version" {
  description = "The object version containing the function's deployment package. Conflicts with filename and image_uri."
  default     = null
  type        = string
}

variable "source_code_hash" {
  description = <<EOF
  Used to trigger updates. Must be set to a base64-encoded SHA256 hash of the package file specified with either
  filename or s3_key. The usual way to set this is filebase64sha256('file.zip') where 'file.zip' is the local filename
  of the lambda function source archive.
  EOF
  default     = ""
  type        = string
}

variable "ssm_parameter_names" {
  description = <<EOF
  List of AWS Systems Manager Parameter Store parameter names. The IAM role of this Lambda function will be enhanced
  with read permissions for those parameters. Parameters must start with a forward slash and can be encrypted with the
  default KMS key.
  EOF
  default     = null
  type        = list(string)
}

variable "timeout" {
  description = "The amount of time the Lambda Function has to run in seconds."
  default     = 3
  type        = number
}

variable "tracing_config_mode" {
  description = "Tracing config mode of the Lambda function. Can be either PassThrough or Active."
  default     = null
  type        = string
}

variable "vpc_config" {
  description = <<EOF
  Provide this to allow your function to access your VPC (if both 'subnet_ids' and 'security_group_ids' are empty then
  vpc_config is considered to be empty or unset, see https://docs.aws.amazon.com/lambda/latest/dg/vpc.html for details).
  EOF
  default     = null
  type = object({
    security_group_ids = list(string)
    subnet_ids         = list(string)
  })
}

variable "lambda_role_source_policy_documents" {
  description = "Provide a list of JSON policy documents that need to be added to the Lamba's execution IAM Role."
  default     = []
  type        = list(string)
}

variable "file_system_config" {
  description = <<EOF
  Provide EFS file system access point ARN and path where the function can access the file system.
  The path must start with '/mnt/'.
  EOF
  default     = null
  type = object({
    local_mount_path = string
    arn              = string
  })
}

variable "dead_letter_config_target_arn" {
  description = <<EOF
  ARN of an SNS topic or SQS queue to notify when an invocation fails. If this option is used, the function's IAM role
  must be granted suitable access to write to the target object, which means allowing either the sns:Publish or
  sqs:SendMessage action on this ARN, depending on which service is targeted.
  EOF
  default     = null
  type        = string
}

variable "ephemeral_storage_size" {
  description = <<EOF
  The size of the Lambda function ephemeral storage (/tmp) in MB.
  The minimum supported value is 512 MB and the maximum is 10240 MB. When null, the AWS default is used.
  EOF
  default     = null
  type        = number
}

variable "invoke_function_permissions" {
  description = <<EOF
  Defines which external source(s) can invoke this function (action `lambda:InvokeFunction`). Attributes map to those of
  [aws_lambda_permission](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission).
  Only `principal` and `source_arn` are exposed; declare more complex permissions outside of this module.
  EOF
  default     = []
  type = list(object({
    principal  = string
    source_arn = string
  }))
}

variable "permissions_boundary" {
  description = "ARN of the policy that is used to set the permissions boundary for the Lambda IAM role. Empty or null for none."
  default     = ""
  type        = string
}

variable "custom_iam_policy_arns" {
  description = "ARNs of custom IAM policies to attach to the Lambda IAM role."
  default     = []
  type        = set(string)
}

variable "inline_iam_policy" {
  description = "Inline IAM policy document (JSON) to attach to the Lambda IAM role. Null for none."
  default     = null
  type        = string
}

variable "iam_policy_description" {
  description = "Description of the SSM read IAM policy created when `ssm_parameter_names` is set."
  default     = "Provides minimum SSM read permissions."
  type        = string
}
