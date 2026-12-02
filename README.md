# CI/CD Pipeline Integration

A small Flask API that counts visits in Redis. GitHub Actions builds it, Terraform deploys it as two Docker containers, and the workflow tests it at the end.

## What happens on a push to main

1. The workflow checks out the repo and builds the app image (`cicd-app:latest`).
2. Terraform (`kreuzwerker/docker` provider) creates a network, a volume for Redis, and two containers: `cicd-app` and `cicd-redis`.
3. The workflow calls the app twice with curl. If the visit count goes up by one, the app is reading and writing to Redis, and the run passes.

## Where it runs

We used the local Docker option. The workflow runs on GitHub's `ubuntu-latest` runner, which comes with Docker installed, and Terraform deploys to that runner's Docker. That's why the repo has no secrets and no self-hosted runner. Each run starts from a clean machine.

## Files

```
app/                  Flask app, requirements.txt, Dockerfile
terraform/            main.tf, variables.tf, outputs.tf
.github/workflows/    ci-cd.yml
```

## Deploy

On GitHub, push to `main` or open the Actions tab and run "CI/CD Pipeline" by hand.

To run it on your own machine you need Docker and Terraform:

```bash
docker build -t cicd-app:latest ./app
cd terraform
terraform init
terraform apply -auto-approve
```

## Test

```bash
curl http://localhost:8080/health
curl http://localhost:8080/
```

`/health` should return `{"status": "ok", "redis": "connected"}`. Every call to `/` adds 1 to `visits`.

## Tear down

```bash
cd terraform
terraform destroy -auto-approve
```
