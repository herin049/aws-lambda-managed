resource "aws_lambda_function" "this" {
  filename         = var.lambda_zip_path
  function_name    = "${var.lambda_function_name}-${var.environment}"
  role             = aws_iam_role.lambda.arn
  handler          = var.lambda_handler
  architectures    = ["x86_64"]
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  runtime          = var.lambda_runtime
  timeout          = var.lambda_timeout
  memory_size      = var.lambda_memory_size
  publish          = true

  layers = [
    for layer in aws_lambda_layer_version.layers : layer.arn
  ]



  capacity_provider_config {
    lambda_managed_instances_capacity_provider_config {
      capacity_provider_arn = aws_lambda_capacity_provider.this.arn
    }
  }

  environment {
    variables = merge(
      {
        ENVIRONMENT = var.environment

        OTEL_SERVICE_NAME                                = "${var.otel_service_name}-${var.environment}"
        OTEL_TRACES_SAMPLER                              = "always_on"
        OTEL_PROPAGATORS                                 = "tracecontext,baggage"
        OTEL_EXPORTER_OTLP_ENDPOINT                      = "http://localhost:4318"
        OTEL_EXPORTER_OTLP_PROTOCOL                      = "http/protobuf"
        OTEL_TRACES_EXPORTER                             = "otlp"
        OTEL_METRICS_EXPORTER                            = "otlp"
        OTEL_LOGS_EXPORTER                               = "otlp"
        OTEL_LOG_LEVEL                                    = "DEBUG"
        OPENTELEMETRY_COLLECTOR_CONFIG_URI               = "/var/task/resources/collector.yaml"
        OTEL_PYTHON_LOGGING_AUTO_INSTRUMENTATION_ENABLED = "true"
      },
      var.lambda_environment_variables
    )
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_execution,
    aws_iam_role_policy_attachment.lambda_vpc,
    aws_cloudwatch_log_group.lambda_log_group,
    aws_lambda_capacity_provider.this,
    aws_lambda_layer_version.layers,
  ]
}

resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/${var.lambda_function_name}-${var.environment}"
  retention_in_days = 3
}