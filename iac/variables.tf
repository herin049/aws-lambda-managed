variable "aws_region" {
  description = "AWS region to deploy to"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "aws-lambda-managed"
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Lambda function memory in MB"
  type        = number
  default     = 2048
}

variable "lambda_zip_path" {
  description = "Path to the Lambda deployment package zip file"
  type        = string
  default     = "../dist/lambda.zip"
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.14"
}

variable "lambda_handler" {
  description = "Lambda function handler"
  type        = string
  default     = "ec2lambda.entrypoints.aws_lambda.handler"
}

variable "lambda_layers" {
  description = "List of Lambda layer ARNs to attach to the function"
  type = map(object({
    filename            = string
    layer_name          = string
    compatible_runtimes = list(string)
    description         = string
  }))
  default = {}
}

variable "lambda_environment_variables" {
  description = "Environment variables to set for the Lambda function"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "nat_method" {
  type        = string
  description = "NAT method for private subnets (either 'gateway' or 'instance')"
  default     = "instance"

  validation {
    condition     = var.nat_method == "gateway" || var.nat_method == "instance"
    error_message = "nat_method must be either 'gateway' or 'instance'."
  }
}

variable "otel_service_name" {
  description = "Service name for OpenTelemetry instrumentation"
  type        = string
  default     = "aws-lambda-otel-service"
}
