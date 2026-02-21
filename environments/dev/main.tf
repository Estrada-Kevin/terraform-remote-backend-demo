terraform {
  backend "s3" {}
}

module "app" {
  source = "../../modules/app"
  env    = var.env
  name   = var.name
}
