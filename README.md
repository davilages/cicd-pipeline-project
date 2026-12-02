# CI/CD Pipeline Integration

A small Flask app that counts visits in Redis. On every push to `main`, GitHub Actions builds the app image, Terraform deploys it and Redis as two Docker containers, and the workflow tests the result with curl.

## Deploy

Push to `main`, or run the "CI/CD Pipeline" workflow from the Actions tab.

To deploy on your own machine (needs Docker and Terraform):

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

`/health` returns `{"redis":"connected","status":"ok"}`, and each call to `/` adds 1 to `visits`.