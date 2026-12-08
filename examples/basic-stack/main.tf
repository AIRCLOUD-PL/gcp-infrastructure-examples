# Basic stack example: VPC network + private Cloud SQL + Secret Manager + IAM
#
# Composes four real AIRCLOUD-PL modules into one stack with genuine dependencies:
#   - gcp-vpc-network-module    -> VPC network with a dedicated subnet for the
#                                  database tier
#   - gcp-cloud-sql-module      -> Cloud SQL instance reachable only by private IP,
#                                  inside that VPC (no public IP configured)
#   - gcp-secret-manager-module -> secret holding the database password that
#                                  gcp-cloud-sql-module generated for the app user
#   - gcp-iam-module            -> project-level IAM binding granting the app's
#                                  service account permission to connect to Cloud SQL
#
# Why this composition and not another: a private database is the one resource in
# this catalog that genuinely needs a network AND a generated credential AND an
# access grant to be usable end to end, so it exercises every kind of dependency a
# real stack has, not just a chain of resource IDs:
#   - resource dependency:    cloud_sql.private_network -> vpc.network_self_link
#   - generated-value dependency: the secret's value is cloud_sql's own
#     generated_user_passwords output, so the password that lands in Secret Manager
#     is the one that actually works against the database that actually exists -
#     never a literal typed into the example.
#   - access dependency: the IAM binding's member and the secret's own iam_members
#     grant are the same service account, so one identity ends up with exactly the
#     two grants it needs (read the secret, connect to the database) and no more.
#
# google_compute_global_address / google_service_networking_connection (Private
# Service Access peering) and the service account are plain provider resources, not
# catalog modules: this catalog has no "private service access" or "service
# account" module (neither is a resource family worth its own repo), but a private
# Cloud SQL instance genuinely needs both, so the example wires them in directly
# instead of inventing a module around a single resource.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }
}

provider "google" {
  project = "basic-stack-example-project"
  region  = "europe-west1"
}

module "vpc" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-vpc-network-module.git?ref=v1.0.0"

  project_id   = "basic-stack-example-project"
  network_name = "vpc-basic-stack-example"
  routing_mode = "REGIONAL"

  subnets = {
    "database" = {
      region                   = "europe-west1"
      ip_cidr_range            = "10.10.0.0/24"
      private_ip_google_access = true
    }
  }
}

# Private Service Access: reserves an internal IP range and peers it with Google's
# managed services network, so a Cloud SQL instance on this VPC can be given a
# private IP at all. One-off plumbing a private database needs, not a resource
# family of its own - plain provider resources, wired to the vpc module's output.
resource "google_compute_global_address" "private_service_access" {
  name          = "psa-basic-stack-example"
  project       = "basic-stack-example-project"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = module.vpc.network_self_link
}

resource "google_service_networking_connection" "private_service_access" {
  network                 = module.vpc.network_self_link
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_service_access.name]
}

module "cloud_sql" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module.git?ref=v1.0.0"

  project_id       = "basic-stack-example-project"
  instance_name    = "sql-basic-stack-example"
  database_version = "POSTGRES_17"
  region           = "europe-west1"
  tier             = "db-custom-2-4096"

  # Private IP only, inside the vpc module's network - no public_ip_address ever
  # populated. Depends on the peering connection above actually existing first.
  private_network = module.vpc.network_self_link

  databases = ["appdb"]
  users = {
    # password left unset -> the module generates one via random_password and
    # surfaces it through generated_user_passwords, picked up by the secret below.
    app = {}
  }

  depends_on = [google_service_networking_connection.private_service_access]
}

resource "google_service_account" "app" {
  project      = "basic-stack-example-project"
  account_id   = "app-basic-stack-example"
  display_name = "Basic stack example - application identity"
}

module "secrets" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-secret-manager-module.git?ref=v1.0.0"

  project_id = "basic-stack-example-project"

  secrets = {
    db_password = {
      secret_id = "basic-stack-example-db-password"
      # The actual password gcp-cloud-sql-module generated for the "app" user -
      # never a literal value typed into this file.
      secret_value = module.cloud_sql.generated_user_passwords["app"]
      iam_members = [
        {
          role   = "roles/secretmanager.secretAccessor"
          member = "serviceAccount:${google_service_account.app.email}"
        }
      ]
    }
  }
}

module "iam" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-iam-module.git?ref=v1.0.0"

  scope_type = "project"
  scope_id   = "basic-stack-example-project"

  bindings = {
    app_cloudsql_client = {
      role    = "roles/cloudsql.client"
      members = ["serviceAccount:${google_service_account.app.email}"]
    }
  }
}

output "network_id" {
  description = "ID of the VPC network"
  value       = module.vpc.network_id
}

output "database_subnet_id" {
  description = "ID of the subnet the database tier lives in"
  value       = module.vpc.subnet_ids["database"]
}

output "cloud_sql_instance_connection_name" {
  description = "Connection name of the Cloud SQL instance (project:region:instance)"
  value       = module.cloud_sql.instance_connection_name
}

output "cloud_sql_private_ip_address" {
  description = "Private IP address of the Cloud SQL instance"
  value       = module.cloud_sql.private_ip_address
}

output "db_password_secret_id" {
  description = "Secret Manager resource ID holding the generated database password"
  value       = module.secrets.secret_ids["db_password"]
}

output "app_service_account_email" {
  description = "Email of the service account granted access to the secret and to Cloud SQL"
  value       = google_service_account.app.email
}
