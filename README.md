# Observability with Go, AWS Lambda, CloudWatch and X-Ray

This project demonstrates a simple yet powerful observability setup using AWS Lambda functions written in Go. It uses AWS X-Ray for distributed tracing, CloudWatch for logs and metrics, and is fully provisioned with Terraform. The deployment and build processes are automated via a Makefile.

## 🛠️ Stack

- Go (1.22+)
- AWS Lambda with `provided.al2023` runtime
- AWS API Gateway (HTTP)
- AWS X-Ray (tracing)
- AWS CloudWatch (logs and metrics)
- Terraform (infrastructure as code)
- Makefile (build and deploy automation)

## 📁 Project Structure

```
.
├── Makefile                 # Build and deploy automation
├── order-service/           # "Order" API
├── payment-service/         # "Payment" API
│   └── main.go
├── terraform/               # Terraform folder
│   └── main.tf                  # Full infrastructure using Terraform
│   └── app-order-lambda.zip     # Generated binary for Lambda
│   └── app-payment-lambda.zip   # Generated binary for Lambda
└── README.md
```

## 🚀 Getting Started

### Prerequisites

- [Go](https://go.dev/dl/) 1.22 or later
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) configured with credentials
- [Terraform](https://developer.hashicorp.com/terraform/downloads)

### 1. Configure your AWS profile

Set your AWS profile environment variable (replace `your-profile`):

```bash
export AWS_PROFILE=your-profile
```

### 2. Build and Deploy

This command will:

- Compile both Go services
- Zip the binaries with the correct bootstrap file for Lambda
- Apply the infrastructure via Terraform

```bash
make deploy
```

### 3. Run Locally (for testing)

You can run each service locally without deploying to Lambda:

```bash
cd order-service
go run main.go

# In another terminal
curl -X POST http://localhost:8080/order
```

> The local version will skip tracing/X-Ray and call the payment service directly via HTTP.

## 📊 Observability

This example demonstrates how to trace distributed requests between two Lambda-based APIs using AWS X-Ray.

- `order-service` calls `payment-service` using the `PAYMENT_API_URL` environment variable (automatically injected via Terraform).
- Both services have X-Ray tracing enabled (`Active tracing`).
- Logs and traces are visible in AWS Console via:
  - **CloudWatch Logs**
  - **X-Ray Traces**

### Optional: Visual Dashboards with Grafana

You can extend this setup with [Amazon Managed Grafana](https://docs.aws.amazon.com/grafana/latest/userguide/AMG.html) to visualize metrics and traces with richer dashboards.

## ⚙️ Environment Variables

- `PAYMENT_API_URL`: Set automatically in the `order` function to reference the deployed payment API URL.

## 📌 Notes

- Uses Go custom runtime via `provided.al2023`. Go binaries are wrapped using a `bootstrap` file.
- Terraform automatically links the two services and passes variables between them.
- You can modify and extend this setup for additional services or more advanced tracing.

## Cleanup

To destroy all created infrastructure:

```bash
make destroy
```

## 📄 License

MIT
