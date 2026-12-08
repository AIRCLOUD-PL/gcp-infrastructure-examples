# Define this module's outputs here.
#
# Never output a secret value, even marked `sensitive = true`, unless the
# caller genuinely cannot get it any other way. An identifier (ARN, ID,
# self_link) is almost always enough - prefer that to re-exposing a value
# through Terraform state readers that don't need it.
