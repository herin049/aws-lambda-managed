# AWS Lambda Managed Instances on EC2

Demonstration on how to deploy AWS Lambda functions on EC2 instances using the newly introduced Lambda Managed Instances with OpenTelemetry instrumentation for observability.

## Overview

This project provides basic IAC for running AWS Lambda functions on EC2 using AWS Lambda managed instances (see https://docs.aws.amazon.com/lambda/latest/dg/lambda-managed-instances.html). 

Managed instances provide a number of advantages over traditional Lambda execution environments especially for IO bound workloads or applications requiring longer execution times.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                           VPC                                   │
│  ┌──────────────────────┐    ┌────────────────────────────────┐ │
│  │    Public Subnet     │    │       Private Subnet           │ │
│  │                      │    │                                │ │
│  │  ┌────────────────┐  │    │  ┌──────────────────────────┐  │ │
│  │  │ NAT Instance/  │  │    │  │   Lambda Capacity        │  │ │
│  │  │ NAT Gateway    │◄─┼────┼──│   Provider (EC2)         │  │ │
│  │  └────────────────┘  │    │  │                          │  │ │
│  │          │           │    │  │  ┌────────────────────┐  │  │ │
│  └──────────┼───────────┘    │  │  │  Lambda Function   │  │  │ │
│             │                │  │  │  + OTel Collector  │  │  │ │
│  ┌──────────▼───────────┐    │  │  └────────────────────┘  │  │ │
│  │  Internet Gateway    │    │  └──────────────────────────┘  │ │
│  └──────────────────────┘    └────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                    │
                    ▼
            ┌───────────────┐
            │    Grafana    │
            │  (OTLP Sink)  │
            └───────────────┘
```

## Prerequisites

- [uv](https://docs.astral.sh/uv/) - Python package manager
- [just](https://github.com/casey/just) - Command runner
- [OpenTofu](https://opentofu.org/) or Terraform
- AWS CLI configured with appropriate credentials
- Python

## Project Structure

```
├── iac/                      # Infrastructure as Code (Terraform/OpenTofu)
│   ├── cap_provider.tf       # Lambda capacity provider configuration
│   ├── iam.tf                # IAM roles and policies
│   ├── lambda.tf             # Lambda function resource
│   ├── layers.tf             # Lambda layers configuration
│   ├── layers.auto.tfvars    # Layer definitions
│   ├── nat.tf                # NAT gateway/instance configuration
│   ├── variables.tf          # Input variables
│   └── vpc.tf                # VPC, subnets and security groups
├── layers/                   # Lambda layer ZIP files
│   ├── otel-collector-layer.zip
│   └── otel-python-layer.zip
├── resources/
│   └── collector.yaml        # OpenTelemetry Collector configuration
├── src/ec2lambda/            # Application source code
│   └── entrypoints/
│       └── aws_lambda.py     # Lambda handler
├── tests/                    # Test suite
├── justfile                  # Build and deployment commands
└── pyproject.toml            # Python project configuration
```

## Quick Start

### 1. Install Dependencies

```bash
just install
```

### 2. Configure Environment

Create `iac/secrets.auto.tfvars` for Terraform variables:

```hcl
lambda_environment_variables = {
  GRAFANA_OTLP_ENDPOINT = "https://your-grafana-instance.grafana.net/otlp"
  GRAFANA_AUTH_TOKEN    = "Basic <base64-encoded-credentials>"
}
```

For OpenTelemetry instrumentation, you will need to build or download the required Lambda layers. See the [opentelemetry-lambda](
    https://github.com/open-telemetry/opentelemetry-lambda
) repository for instructions.

### 3. Build the Lambda Package

```bash
just package
```

### 4. Deploy Infrastructure

```bash
# Initialize Terraform/OpenTofu
just init

# Preview changes
just plan

# Apply changes
just apply
```

## Available Commands

| Command | Description |
|---------|-------------|
| `just install` | Install development dependencies |
| `just package` | Build Lambda deployment ZIP |
| `just inspect` | Package and display contents |
| `just init [env]` | Initialize Terraform (default: dev) |
| `just plan [env]` | Plan infrastructure changes |
| `just apply [env]` | Apply infrastructure changes |
| `just destroy [env]` | Destroy infrastructure |
| `just test` | Run tests |
| `just test-cov` | Run tests with coverage |
| `just fmt` | Format code with Ruff |
| `just lint` | Lint code with Ruff |
| `just typecheck` | Type check with Pyrefly |
| `just clean` | Remove build artifacts |

## Configuration

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `aws_region` | `us-east-1` | AWS region for deployment |
| `environment` | `dev` | Environment name (dev, staging, prod) |
| `lambda_function_name` | `aws-lambda-managed` | Base name for Lambda function |
| `lambda_timeout` | `30` | Function timeout in seconds |
| `lambda_memory_size` | `2048` | Memory allocation in MB |
| `lambda_runtime` | `python3.14` | Python runtime version |
| `nat_method` | `instance` | NAT type: `gateway` or `instance` |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |

### Capacity Provider Settings

The Lambda capacity provider is configured with:

- **Architecture**: x86_64
- **Instance Types**: m6a.large
- **Scaling Mode**: Auto
- **Max vCPUs**: 30

Modify `iac/cap_provider.tf` to adjust these settings.

## OpenTelemetry

The project includes pre-configured OpenTelemetry instrumentation:

### Lambda Layers

1. **otel-collector-layer**: OpenTelemetry Collector Lambda Extension
2. **otel-python-layer**: Python auto-instrumentation

### Collector Configuration

The collector (`resources/collector.yaml`) is configured to:

- Receive telemetry via OTLP
- Capture Lambda platform telemetry events
- Batch and export to Grafana Cloud (or any OTLP-compatible backend)
- Export traces, metrics, and logs

### Environment Variables

The Lambda function is pre-configured with OpenTelemetry environment variables for automatic instrumentation. See `iac/lambda.tf` for the complete list.

## License

Apache 2.0
