variable "project_name" { type = string }
variable "environment" { type = string }
variable "service_names" {
  type    = list(string)
  default = ["user-service", "order-service", "product-service"]
}
variable "tags" {
  type    = map(string)
  default = {}
}
