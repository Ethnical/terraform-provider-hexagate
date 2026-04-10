# Terraform Hexagate Provider

The Hexagate Provider enables [Terraform](https://www.terraform.io/) to manage [Hexagate](https://www.hexagate.com/) resources.

## Documentation

See [docs](docs/README.md).

## Development

### Prerequisites

- [Go](https://go.dev/) >= 1.23
- [Terraform](https://www.terraform.io/) >= 1.5

### Build

```bash
go build -o terraform-provider-hexagate
```

### Testing

Every change to this provider should be validated with both unit and acceptance tests before merging.

#### 1. Unit tests (no API needed)

```bash
go test ./provider/ -v -run 'Test[^A]' -timeout 60s
```

These test the JSON comparison logic used for API response normalization. They run offline and complete in under a second.

#### 2. Acceptance tests (requires API credential)

Acceptance tests create real monitors against the Hexagate API, verify state consistency, and auto-destroy. They are the primary way to catch provider bugs.

```bash
export HEXAGATE_API_TOKEN="<your-test-instance-credential>"
TF_ACC=1 go test ./provider/ -run 'TestAcc' -v -timeout 300s
```

Run a single test:

```bash
TF_ACC=1 HEXAGATE_API_TOKEN="..." go test ./provider/ -run TestAccMonitorResource_paramsConsistency -v -timeout 120s
```

Tests skip automatically when `HEXAGATE_API_TOKEN` is not set.

#### 3. Manual testing with dev overrides

For testing against your own Terraform configs (e.g., verifying behavior with `for_each`, complex params):

**Step 1** — Build the provider:

```bash
go build -o terraform-provider-hexagate
```

**Step 2** — Create `~/.terraformrc` pointing Terraform at your local build:

```hcl
provider_installation {
  dev_overrides {
    "registry.terraform.io/smartcontracts/hexagate" = "/absolute/path/to/this/repo"
  }
  direct {}
}
```

**Step 3** — Run Terraform as usual. It will use your local build instead of the registry. No version bump needed, no `terraform init` required.

```bash
terraform plan
terraform apply
terraform plan   # Should show "No changes" — this is the drift check
terraform destroy
```

**Step 4** — Remove `~/.terraformrc` when done.

### CI

To set up CI for this repo, add a GitHub Actions workflow that runs:

- **Unit tests** on every PR (no credentials needed)
- **Acceptance tests** on push to `main` or when `HEXAGATE_API_TOKEN` is available

Store the test API credential as a GitHub Actions secret (`HEXAGATE_API_TOKEN`). This should be a **test instance** credential, not production.

### Checklist for every provider change

- [ ] `go build ./...` — compiles without errors
- [ ] Unit tests pass: `go test ./provider/ -run 'Test[^A]' -v`
- [ ] Acceptance tests pass: `TF_ACC=1 HEXAGATE_API_TOKEN=... go test ./provider/ -run TestAcc -v`
- [ ] Manual drift check: `terraform apply` then `terraform plan` shows no changes
- [ ] No credentials or `.tfvars` files committed (`.gitignore` covers this)
