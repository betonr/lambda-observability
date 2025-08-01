provider "aws" {
  region = "sa-east-1"
}

# IAM Role para ambas as Lambdas
resource "aws_iam_role" "lambda_exec_role" {
  name = "lambda-observability-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "cloudwatch_attach" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "xray_attach" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

# ---------------------------------------
# PAYMENT LAMBDA
# ---------------------------------------

resource "aws_lambda_function" "payment_lambda" {
  function_name = "paymentLambda"
  filename      = "${path.module}/app-payment-lambda.zip"
  handler       = "bootstrap"
  runtime       = "provided.al2023"
  role          = aws_iam_role.lambda_exec_role.arn
  timeout       = 5

  tracing_config {
    mode = "Active"
  }

  source_code_hash = filebase64sha256("${path.module}/app-payment-lambda.zip")
}

resource "aws_apigatewayv2_api" "payment_api" {
  name          = "payment-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "payment_integration" {
  api_id           = aws_apigatewayv2_api.payment_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.payment_lambda.invoke_arn
}

resource "aws_apigatewayv2_route" "payment_route" {
  api_id    = aws_apigatewayv2_api.payment_api.id
  route_key = "POST /payment"
  target    = "integrations/${aws_apigatewayv2_integration.payment_integration.id}"
}

resource "aws_apigatewayv2_stage" "payment_stage" {
  api_id      = aws_apigatewayv2_api.payment_api.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "payment_api_invoke" {
  statement_id  = "AllowInvokeFromApiGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.payment_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.payment_api.execution_arn}/*/*"
}

# ---------------------------------------
# ORDER LAMBDA
# ---------------------------------------

resource "aws_lambda_function" "order_lambda" {
  filename         = "${path.module}/app-order-lambda.zip"
  function_name    = "orderLambda"
  role             = aws_iam_role.lambda_exec_role.arn
  handler          = "bootstrap"
  runtime          = "provided.al2023"
  timeout          = 10
  memory_size      = 128

  tracing_config {
    mode = "Active"
  }

  environment {
    variables = {
      PAYMENT_API_URL = "${aws_apigatewayv2_api.payment_api.api_endpoint}/payment"
    }
  }

  source_code_hash = filebase64sha256("${path.module}/app-order-lambda.zip")
}

resource "aws_apigatewayv2_api" "order_api" {
  name          = "order-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "order_integration" {
  api_id           = aws_apigatewayv2_api.order_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.order_lambda.invoke_arn
}

resource "aws_apigatewayv2_route" "order_route" {
  api_id    = aws_apigatewayv2_api.order_api.id
  route_key = "POST /orders"
  target    = "integrations/${aws_apigatewayv2_integration.order_integration.id}"
}

resource "aws_apigatewayv2_stage" "order_stage" {
  api_id      = aws_apigatewayv2_api.order_api.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "order_api_invoke" {
  statement_id  = "AllowInvokeFromApiGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.order_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.order_api.execution_arn}/*/*"
}
