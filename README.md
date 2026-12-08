<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# gcp-infrastructure-examples

**GCP Infrastructure Examples — a composed, validated Terraform stack built from AIRCLOUD-PL modules.**

[![CI](https://github.com/AIRCLOUD-PL/gcp-infrastructure-examples/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/gcp-infrastructure-examples/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/gcp-infrastructure-examples?sort=semver)](https://github.com/AIRCLOUD-PL/gcp-infrastructure-examples/releases)

Real AIRCLOUD-PL GCP modules wired together, end to end. This repository is **not a
module** and has no root configuration — it is where several modules meet and
depend on each other, so you can see a stack working as one thing instead of in
isolation. For single-module examples see the `examples/` directory of each module
repository (listed in the [module catalog](https://aircloud-pl.github.io/)).

## What's inside

```
gcp-infrastructure-examples/
├── examples/
│   └── basic-stack/main.tf   # working example: VPC + private Cloud SQL + Secret
│                              # Manager + IAM, genuinely wired together
└── test/examples_test.go     # Go test skeleton: checks that the example and docs exist
```

### `examples/basic-stack/`

A private-database stack built from four AIRCLOUD-PL modules:

1. [`gcp-vpc-network-module`](https://github.com/AIRCLOUD-PL/gcp-vpc-network-module) creates the VPC network and a subnet for the database tier.
2. [`gcp-cloud-sql-module`](https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module) creates a Cloud SQL instance reachable only by private IP, inside that VPC.
3. [`gcp-secret-manager-module`](https://github.com/AIRCLOUD-PL/gcp-secret-manager-module) creates a secret holding the database password Cloud SQL generated for the app user.
4. [`gcp-iam-module`](https://github.com/AIRCLOUD-PL/gcp-iam-module) grants the app's service account permission, at project scope, to connect to Cloud SQL.

Why this composition: a private database is the one resource in this catalog that
genuinely needs a network *and* a generated credential *and* an access grant to be
usable end to end, so the example exercises every kind of dependency a real stack
has, not just a chain of resource IDs:

- **Resource dependency** — `cloud_sql.private_network` is `vpc.network_self_link`: the
  database literally lives inside the network the first module created.
- **Generated-value dependency** — the secret's value is `cloud_sql`'s own
  `generated_user_passwords["app"]` output. The password that lands in Secret Manager
  is the one that actually works against the database that actually exists; nothing
  is typed as a literal.
- **Access dependency** — the IAM binding's member and the secret's own `iam_members`
  grant are the *same* service account, so one identity ends up with exactly the two
  grants it needs (read the secret, connect to the database) and nothing more.

`google_compute_global_address` / `google_service_networking_connection` (the
Private Service Access peering a private Cloud SQL instance needs) and the service
account are plain provider resources, not catalog modules — this catalog has no
"private service access" or "service account" module, since neither is a resource
family worth its own repo, but a private Cloud SQL instance genuinely needs both.

Try it locally (no GCP credentials needed to validate):

```bash
cd examples/basic-stack
terraform init -backend=false
terraform validate
```

## Usage

Consume the modules from your own root configuration with a pinned tag.
`examples/basic-stack/` shows the full, wired-together pattern; in short:

```hcl
module "vpc" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-vpc-network-module.git?ref=v1.0.0"
  # ...
}

module "cloud_sql" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-cloud-sql-module.git?ref=v1.0.0"
  private_network = module.vpc.network_self_link
  # ...
}

module "secrets" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-secret-manager-module.git?ref=v1.0.0"
  # secret_value = module.cloud_sql.generated_user_passwords["app"]
  # ...
}

module "iam" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-iam-module.git?ref=v1.0.0"
  # ...
}
```

Check the repository locally the same way CI does:

```bash
git clone https://github.com/AIRCLOUD-PL/gcp-infrastructure-examples.git
cd gcp-infrastructure-examples
terraform fmt -check -recursive
```

## Contributing

See the [catalog-wide contribution guide](https://github.com/AIRCLOUD-PL/.github/blob/main/.github/CONTRIBUTING.md) — this repo inherits it automatically and doesn't need its own copy.

## License

MIT, see [LICENSE](LICENSE).

## Reference

<!-- BEGIN_TF_DOCS -->
This repository has no root module, so there are no generated inputs or outputs here.
See `examples/basic-stack/main.tf` and the module repositories for their generated reference.
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD GCP module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with GCP landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
