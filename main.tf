# Define this module's resources here.
#
# Before writing a resource block, verify its real current schema rather
# than relying on memory - provider schemas drift across major versions.
# Either check the provider's Terraform Registry docs, or empirically:
#
#   mkdir -p /tmp/schema-check && cd /tmp/schema-check
#   cat > main.tf <<'EOF'
#   terraform {
#     required_providers { <provider> = { source = "...", version = "~> X.0" } }
#   }
#   provider "<provider>" { ... }
#   EOF
#   terraform init && terraform providers schema -json | less
#
# Delete the scratch dir when done; never commit it.
