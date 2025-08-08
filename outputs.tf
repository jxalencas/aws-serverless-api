# outputs.tf
# Outputs for API Gateway and Lambda

output "api_invoke_url" {
  description = "Base invoke URL for the API Gateway HTTP API."
  value       = aws_apigatewayv2_api.http_api.api_endpoint
}

output "lambda_arn" {
  description = "ARN of the Lambda function."
  value       = aws_lambda_function.hello_lambda.arn
}
