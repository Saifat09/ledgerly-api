# ledgerly-api

[![ci](https://github.com/Saifat09/ledgerly-api/actions/workflows/ci.yml/badge.svg)](https://github.com/Saifat09/ledgerly-api/actions/workflows/ci.yml)

Supporting artefacts for **"Ledgerly: A DevOps Delivery Strategy for a Growing SaaS Start-up"**
(Learnkey Institute, *Award in Introduction to DevOps: Principles and Practices*, Scenario B).

The application is intentionally tiny: a Flask service with a `/health` endpoint and one piece of
business logic (`POST /invoices/total`). It exists to show the delivery practices described in the
report working end to end: trunk-based branches and pull requests, a CI pipeline with quality gates,
an immutable container image, and infrastructure as code.

| Report section | Evidence in this repository |
|---|---|
| Part 2: version control | Short-lived branches merged by pull request, Conventional Commits, annotated tag `v1.0.0`, `CODEOWNERS` |
| Part 3: CI/CD and quality gates | [`.github/workflows/ci.yml`](.github/workflows/ci.yml) |
| Part 4: containers | [`Dockerfile`](Dockerfile) |
| Part 4: infrastructure as code | [`infra/`](infra) |
| Part 5: shift-left security | SHA-pinned actions, read-only CI token, Trivy image scan, Checkov policy scan, Dependabot |

## Run it locally

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements-dev.txt
ruff check .                                       # lint (quality gate 1)
pytest --cov=app --cov-fail-under=80               # tests + coverage floor (quality gate 2)

docker build --build-arg APP_VERSION=local -t ledgerly-api:local .
docker run --rm -p 8000:8000 ledgerly-api:local
curl localhost:8000/health
curl -X POST localhost:8000/invoices/total -H 'Content-Type: application/json' \
     -d '{"lines":[{"qty":2,"unit_price":"10.00"}]}'
```

## The pipeline

Every pull request to `main`, every push to `main` and every release tag runs three jobs:

| Job | Gate | Fails the build when |
|---|---|---|
| `test` | 1. Lint (`ruff`) | Any lint error |
| `test` | 2. Unit tests with coverage floor | A test fails or coverage drops below 80% |
| `iac` | `terraform fmt` and `terraform validate` | Terraform is badly formatted or invalid |
| `iac` | 5. Policy as code (Checkov) | A security policy fails without a written, reviewed skip reason |
| `build` | 3. Smoke test | The built container does not answer `/health` with its own version |
| `build` | 4. Image scan (Trivy) | The image has a fixable HIGH or CRITICAL vulnerability |

The image is built **once** per commit; the smoke test and the scan run against that same image.

Supply-chain hardening:

- The workflow token is read-only (`permissions: contents: read`), and checkout does not keep credentials.
- Every third-party action is pinned to a full commit SHA, not a tag. In March 2026 attackers
  force-pushed 76 of 77 `aquasecurity/trivy-action` tags to credential-stealing code; a workflow
  pinned to a SHA could not have been redirected. The Trivy binary version is pinned as well.
- Dependabot proposes weekly updates for Python packages, the base image and the pinned actions.

## Branching and releases

- `main` is the trunk. Work happens on short-lived branches (`feature/...`, `infra/...`, `docs/...`)
  merged through a pull request with passing checks. The first four commits were made directly to
  `main` to bootstrap the repository, before branch protection was switched on.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/).
- Releases are annotated semantic-version tags (`v1.0.0`). The tag's CI run builds the image with
  `APP_VERSION=v1.0.0`, and `/health` reports it, so a running container can be traced to its tag.

## Infrastructure as code

`infra/modules/ecs-service` is one reusable AWS ECS Fargate service (task definition, service with a
deployment circuit breaker that rolls back automatically, CPU target-tracking autoscaling, and a
KMS-encrypted log group). `infra/terraform` calls it once; only the reviewed files in `env/` and
`backend/` differ between staging and production, and each environment has its own encrypted state
file with S3 native locking.

```bash
cd infra/terraform
terraform init -backend-config=backend/staging.s3.tfbackend
terraform plan -var-file=env/staging.tfvars \
  -var="image=<registry>/ledgerly-api@sha256:<64-hex-digest>"
```

The `image` variable rejects anything not pinned by `sha256` digest, enforcing "build once, promote
by digest". Account IDs and ARNs in `env/*.tfvars` are illustrative placeholders. After the first
real `terraform init`, commit the generated `.terraform.lock.hcl` so every environment uses
identical provider builds.

## Repository layout

```
.github/workflows/ci.yml        CI pipeline
.github/dependabot.yml          Automated dependency updates
.github/CODEOWNERS              Expert review for infra and CI changes
app/                            Flask app factory, /health, invoice logic
tests/                          pytest unit and endpoint tests
Dockerfile, .dockerignore       Multi-stage, non-root container build
infra/modules/ecs-service/      Reusable Terraform module
infra/terraform/                Root configuration, per-environment vars and backends
```
