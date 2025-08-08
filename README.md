# AWS Serverless API Terraform Project

## Overview
This project provisions a minimal, production-ready AWS serverless API using Terraform. The API exposes a single HTTP endpoint (`GET /hello`) via API Gateway, which triggers a Python 3.12 Lambda function returning a static JSON message. The infrastructure includes all necessary AWS resources for a low-traffic, production-ready deployment.

## Architecture Diagram
```mermaid
graph TD
  subgraph AWS
    Client --> APIGW["API Gateway HTTP API"]
    APIGW --> Route["GET /hello"]
    Route --> Lambda((Lambda Function))
    Lambda --> CWL["CloudWatch Logs"]
    Lambda -.-> IAM["IAM Role"]
  end
```

## Components
- **Lambda**: Python 3.12 function, handler in `lambda/index.py`, returns static JSON.
- **API Gateway HTTP API (v2)**: Exposes `/hello` endpoint, integrates with Lambda.
- **IAM Role**: Grants Lambda permissions for execution and CloudWatch Logs.
- **CloudWatch Logs**: Stores Lambda logs with 14-day retention.
- **Terraform Outputs**: API Gateway invoke URL and Lambda ARN.

## Getting Started
### Prerequisites
- [Terraform](https://www.terraform.io/downloads.html) >= 1.5.6
- AWS CLI configured with appropriate credentials

### Setup Instructions
1. **Clone the repository** and navigate to the project root.
2. **Edit `terraform.tfvars`**:
   - Set `project_name` (optional, default: `hello-api`)
   - Set `region` (default: `us-east-1` or your preferred AWS region)
3. **Initialize Terraform**:
   ```sh
   terraform init
   ```
4. **Validate the configuration**:
   ```sh
   terraform validate
   ```
   - Fix any errors reported (e.g., missing variables, credentials).
5. **Apply the configuration**:
   ```sh
   terraform apply
   ```
   - Review the plan and confirm to provision resources.
6. **Test the API**:
   - After apply, Terraform will output the `api_invoke_url`.
   - Use `curl` or a browser to test:
     ```sh
     curl <api_invoke_url>/hello
     ```

### Lambda Code
- The Lambda function code is in `lambda/index.py`.
- To update the function, edit `index.py` and re-apply Terraform.

## Outputs
- `api_invoke_url`: The base invoke URL for the API Gateway stage.
- `lambda_arn`: The ARN of the Lambda function.

## Notes & Next Steps
- Edit `terraform.tfvars` with your actual values before deploying.
- Use `terraform validate` to check for errors before applying.
- For production, consider adding authentication, monitoring, or environment separation.

---

© CloudGo AWS Serverless API Example
