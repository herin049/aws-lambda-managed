resource "aws_lambda_layer_version" "layers" {
  for_each = var.lambda_layers

  filename            = each.value.filename
  layer_name          = "${var.lambda_function_name}-${each.value.layer_name}-${var.environment}"
  compatible_runtimes = each.value.compatible_runtimes
  source_code_hash    = filebase64sha256(each.value.filename)

  description = each.value.description
}
