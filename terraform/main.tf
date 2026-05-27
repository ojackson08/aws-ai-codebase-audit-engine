provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Codebase Uploads
resource "aws_s3_bucket" "codebase_uploads" {
  bucket = "ai-codebase-audits-${random_id.bucket_suffix.hex}"
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# DynamoDB Table for Audit Results
resource "aws_dynamodb_table" "audit_results" {
  name           = "ai-audit-results"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "AuditId"

  attribute {
    name = "AuditId"
    type = "S"
  }

  tags = {
    Environment = "Production"
    Project     = "AI-Codebase-Audit"
  }
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_exec" {
  name = "ai_audit_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for Lambda to access S3, Bedrock, and DynamoDB
resource "aws_iam_role_policy" "lambda_policy" {
  name = "ai_audit_lambda_policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = "${aws_s3_bucket.codebase_uploads.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem"
        ]
        Resource = aws_dynamodb_table.audit_results.arn
      },
      {
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel"
        ]
        Resource = "arn:aws:bedrock:us-east-1::foundation-model/anthropic.claude-3-sonnet-20240229-v1:0"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Lambda Function
resource "aws_lambda_function" "audit_engine" {
  filename         = "lambda_function.zip"
  function_name    = "ai-codebase-audit-engine"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "audit_engine.lambda_handler"
  runtime          = "python3.9"
  timeout          = 300 # 5 minutes for Bedrock inference

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.audit_results.name
    }
  }
}

# S3 Bucket Notification to trigger Lambda
resource "aws_lambda_permission" "allow_bucket" {
  statement_id  = "AllowExecutionFromS3Bucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.audit_engine.arn
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.codebase_uploads.arn
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.codebase_uploads.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.audit_engine.arn
    events              = ["s3:ObjectCreated:*"]
    filter_suffix       = ".zip"
  }

  depends_on = [aws_lambda_permission.allow_bucket]
}
