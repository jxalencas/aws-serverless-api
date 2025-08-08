# main.tf
# Root Terraform configuration for AWS provider

provider "aws" {
  region = var.region
}

# Package the Lambda function code into a zip file for deployment
# This uses the archive_file data source to create lambda/function.zip from lambda/index.py
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/index.py"
  output_path = "${path.module}/lambda/function.zip"
}

# Lambda function resource for /hello endpoint
# Uses the IAM role defined in iam.tf for execution
resource "aws_lambda_function" "hello_lambda" {
  function_name    = "${var.project_name}-function"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  role             = aws_iam_role.lambda_exec.arn
  handler          = "index.handler"
  runtime          = "python3.12"
  # Environment variables, VPC config, etc. can be added here if needed
}

# CloudWatch Log Group for Lambda logs
# Ensures logs for the Lambda function are retained for 14 days
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/${aws_lambda_function.hello_lambda.function_name}"
  retention_in_days = 14
  # Remove depends_on to avoid cycle
}

# API Gateway HTTP API (v2)
# Exposes the /hello endpoint and integrates with Lambda
resource "aws_apigatewayv2_api" "http_api" {
  name          = "${var.project_name}-api"
  protocol_type = "HTTP"
}

# Lambda Integration for API Gateway
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id                 = aws_apigatewayv2_api.http_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.hello_lambda.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# Route for GET /hello
resource "aws_apigatewayv2_route" "hello_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "GET /hello"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# Default deployment stage with auto_deploy enabled
resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}

# Lambda permission to allow API Gateway to invoke the Lambda function
resource "aws_lambda_permission" "apigw_lambda" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.hello_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}
