# Each example must independently pass `terraform init -backend=false && terraform validate`
# - this catalog's shared CI only validates the module root, not examples/, so this
# is the only check that catches an example going stale. No real credentials needed.
#
# terraform {
#   required_version = ">= 1.5.0"
#   required_providers {
#     <provider> = { source = "...", version = "~> X.0" }
#   }
# }
#
# provider "<provider>" { ... }
#
# module "this" {
#   source = "../../"
#   ...
# }
