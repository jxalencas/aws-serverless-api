# IAM Role and Policy for Lambda Execution
#
# This file defines the IAM role assumed by the Lambda function, and attaches a policy granting
# permissions to write logs to CloudWatch Logs.

# Allow Lambda service to assume this role
# (Assume Role Policy Document)
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

# IAM Role for Lambda Execution
resource "aws_iam_role" "lambda_exec" {
  name               = "${var.project_name}-lambda-exec-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  # Add tags for identification (optional, but best practice)
  tags = {
    Project = var.project_name
  }
}

# IAM Policy granting CloudWatch Logs permissions
resource "aws_iam_policy" "lambda_logging" {
  name = "${var.project_name}-lambda-logging"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
      Resource = "arn:aws:logs:*:*:*"
    }]
  })
}

# Attach the logging policy to the Lambda execution role
resource "aws_iam_role_policy_attachment" "lambda_logging" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = aws_iam_policy.lambda_logging.arn
}
