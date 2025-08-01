output "payment_lambda_function_name" {
  value = aws_lambda_function.payment_lambda.function_name
}

output "order_lambda_function_name" {
  value = aws_lambda_function.order_lambda.function_name
}

output "order_api_url" {
  value = aws_apigatewayv2_api.order_api.api_endpoint
}

output "payment_api_url" {
  value = aws_apigatewayv2_api.payment_api.api_endpoint
}
