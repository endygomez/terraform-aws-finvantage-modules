# Input variables
variable "name" {
  description = "Name of the Lambda function (also used for IAM role and policy names)"
  type        = string
}

variable "source_file" {
  description = "Path to the ZIP file containing the Lambda binary"
  type        = string
}

variable "environment" {
  description = "Environment variables to inject into the Lambda"
  type        = map(string)
  default     = {}
}

variable "iam_policy_statements" {
  description = "List of IAM policy statements to attach to the Lambda execution role"
  type        = any
  default     = []
}

# IAM role for Lambda execution
resource "aws_iam_role" "lambda_exec" {
  name = "${var.name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_policy" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "custom_policy" {
  count = length(var.iam_policy_statements) > 0 ? 1 : 0

  name = "${var.name}-custom-policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = var.iam_policy_statements
  })
}

# Lambda function
resource "aws_lambda_function" "this" {
  function_name    = var.name
  role             = aws_iam_role.lambda_exec.arn
  handler          = "bootstrap"
  runtime          = "provided.al2023"
  filename         = var.source_file
  source_code_hash = filebase64sha256(var.source_file)
  timeout          = 30

  environment {
    variables = var.environment
  }
}

# Outputs
output "function_name" {
  value = aws_lambda_function.this.function_name
}

output "arn" {
  value = aws_lambda_function.this.arn
}

output "invoke_arn" {
  value = aws_lambda_function.this.invoke_arn
}
