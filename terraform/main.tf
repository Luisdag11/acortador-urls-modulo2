provider "aws" {
  region = var.aws_region
}

# 1. Crear la Tabla de DynamoDB (Si es compartida y ya existe, puedes comentarla o usar 'data')
resource "aws_dynamodb_table" "urls_table" {
  name         = "ShortUrlsTable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Environment = "Production"
    Project     = "UrlShortener"
  }
}

# 2. Archivo ZIP automático para el código de la Lambda
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/index.js"
  output_path = "${path.module}/lambda_function.zip"
}

# 3. Rol de IAM con permisos para la Lambda
resource "aws_iam_role" "lambda_role" {
  name = "url_shortener_post_role"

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

# 4. Políticas del Rol (CloudWatch Logs + Escritura en DynamoDB)
resource "aws_iam_role_policy" "lambda_policy" {
  name = "url_shortener_post_policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem"
        ]
        Resource = aws_dynamodb_table.urls_table.arn
      }
    ]
  })
}

# 5. Definición de la Función Lambda
resource "aws_lambda_function" "shorten_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "UrlShortener-Post-Shorten"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.urls_table.name
    }
  }
}

# 6. API Gateway (HTTP API - Rápido, barato y moderno)
resource "aws_apigatewayv2_api" "http_api" {
  name          = "UrlShortener-API"
  protocol_type = "HTTP"
}

# 7. Integración de API Gateway con la Lambda
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.http_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.shorten_lambda.invoke_arn
}

# 8. Ruta específica: POST /shorten
resource "aws_apigatewayv2_route" "post_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "POST /shorten"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# 9. Etapa de despliegue por defecto ($default)
resource "aws_apigatewayv2_stage" "api_stage" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}

# 10. Permiso para que API Gateway pueda invocar a tu Lambda
resource "aws_lambda_permission" "api_gateway_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.shorten_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}