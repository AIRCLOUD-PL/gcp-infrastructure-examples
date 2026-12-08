terraform {
  required_version = ">= 1.5.0"
  required_providers {
    # Pin to the current latest stable major for the provider this module
    # targets - check the catalog's other modules in the same cloud for the
    # version currently in use (e.g. azurerm ~> 5.0, google ~> 8.0, aws ~> 6.0)
    # so a new module doesn't start life already behind the rest of the catalog.
  }
}
