variable "project" {
  type    = string
  default = "example"
}

output "project" {
  value = var.project
}
