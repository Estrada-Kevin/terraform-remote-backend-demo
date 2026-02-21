resource "null_resource" "app" {
  triggers = {
    env  = var.env
    name = var.name
  }
}
