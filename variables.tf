# Define this module's inputs here.
#
# Conventions this catalog follows:
# - A map(object(...)) keyed by a logical name, not a list, for anything the
#   caller might have more than one of - stable keys survive reordering.
# - Every variable that holds or could hold a secret value is `sensitive = true`,
#   and when the caller can omit it, generate one with `random_password`/`random_id`
#   rather than requiring a plaintext default.
# - Validate enums (`validation { condition = contains([...], var.x) }`) instead
#   of discovering a typo at `apply` time against a real API.
