lambda_layers = {
  "otel_collector" = {
    filename            = "../layers/otel-collector-layer.zip"
    layer_name          = "otel-collector"
    compatible_runtimes = ["python3.9", "python3.10", "python3.11", "python3.12", "python3.13", "python3.14"]
    description         = "OpenTelemetry Collector Lambda Extension"
  }
  "otel_python" = {
    filename            = "../layers/otel-python-layer.zip"
    layer_name          = "otel-python"
    compatible_runtimes = ["python3.9", "python3.10", "python3.11", "python3.12", "python3.13", "python3.14"]
    description         = "OpenTelemetry Python Auto-instrumentation"
  }
}
