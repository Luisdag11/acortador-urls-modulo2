output "api_url" {
  value       = "${aws_apigatewayv2_api.http_api.api_endpoint}/shorten"
  description = "URL del endpoint para acortar enlaces"
}