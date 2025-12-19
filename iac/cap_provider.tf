resource "aws_lambda_capacity_provider" "this" {
  name = "${var.lambda_function_name}-capacity-provider-${var.environment}"

  vpc_config {
    subnet_ids         = [aws_subnet.private.id]
    security_group_ids = [aws_security_group.operator.id]
  }

  permissions_config {
    capacity_provider_operator_role_arn = aws_iam_role.operator.arn
  }

  instance_requirements {
    architectures          = ["x86_64"]
    allowed_instance_types = ["m6a.large"]
  }

  capacity_provider_scaling_config {
    scaling_mode   = "Auto"
    max_vcpu_count = 30
  }
}
