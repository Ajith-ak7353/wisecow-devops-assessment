# Wisecow – DevOps Assessment

## Project Overview

This project demonstrates the containerization, Kubernetes deployment and automated CI/CD implementation of the Wisecow application as part of the AccuKnox DevOps assessment.

The application serves random fortunes using cowsay and is accessible through HTTPS.

## Technologies Used

- Ubuntu 24.04
- Bash
- Docker
- Docker Hub
- Kubernetes
- Minikube
- GitHub Actions
- Self-hosted GitHub Actions Runner
- NGINX Ingress Controller
- OpenSSL

## Architecture

```text
Developer
    |
    v
GitHub Repository
    |
    v
GitHub Actions - CI
    |
    v
Docker Hub
    |
    v
Self-hosted Runner - CD
    |
    v
Minikube Kubernetes Cluster

Client (HTTPS)
    |
    v
NGINX Ingress Controller
    |
    v
Kubernetes Service
    |
    +--------+
    |        |
  Pod 1    Pod 2
```

## Project Structure

```text
.
├── .github/
│   └── workflows/
│       └── ci-cd.yaml
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── .dockerignore
├── .gitignore
├── Dockerfile
├── LICENSE
├── README.md
└── wisecow.sh
```

## Prerequisites

- Docker
- Minikube
- kubectl
- OpenSSL
- Git
- GitHub account
- Docker Hub account

## Docker Build and Run

```bash
docker build -t wisecow:v1 .
docker run -d --name wisecow-test -p 4499:4499 wisecow:v1
```

Test the application:

```bash
curl http://localhost:4499
```

## Docker Hub Repository

https://hub.docker.com/r/ajith7353/wisecow

Pull the published image:

```bash
docker pull ajith7353/wisecow:latest
```

## Kubernetes Deployment

Start Minikube:

```bash
minikube start --driver=docker
```

Apply Kubernetes manifests:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

Verify resources:

```bash
kubectl get pods
kubectl get deployments
kubectl get services
```

Access the application:

```bash
minikube service wisecow-service --url
```

Keep the tunnel running while accessing the generated URL.

## TLS and HTTPS Configuration

Enable the Ingress controller:

```bash
minikube addons enable ingress
```

Wait for the controller:

```bash
kubectl rollout status deployment/ingress-nginx-controller \
  -n ingress-nginx --timeout=180s
```

Generate a self-signed certificate outside the repository:

```bash
mkdir -p ~/wisecow-certs
chmod 700 ~/wisecow-certs

cd ~/wisecow-certs

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout tls.key \
  -out tls.crt \
  -subj "/CN=wisecow.local" \
  -addext "subjectAltName=DNS:wisecow.local"

chmod 600 tls.key
```

Create the Kubernetes TLS Secret:

```bash
kubectl create secret tls wisecow-tls \
  --cert=tls.crt \
  --key=tls.key \
  -n default
```

Apply the Ingress manifest:

```bash
cd ~/wisecow
kubectl apply -f k8s/ingress.yaml
```

Verify HTTPS using port forwarding:

```bash
kubectl port-forward -n ingress-nginx \
  svc/ingress-nginx-controller 8443:443
```

In another terminal:

```bash
curl --cacert ~/wisecow-certs/tls.crt \
  --resolve wisecow.local:8443:127.0.0.1 \
  https://wisecow.local:8443/
```

## CI/CD Pipeline

The GitHub Actions workflow automatically triggers when changes are pushed to the main branch. Manual execution is also supported.

### Continuous Integration

- Checkout source code
- Validate Bash script syntax
- Generate a commit-based Docker image tag
- Authenticate with Docker Hub
- Build and publish the Docker image

### Continuous Deployment

- Execute deployment using a self-hosted runner
- Verify Kubernetes connectivity
- Verify Ingress controller availability
- Validate TLS certificate
- Configure Kubernetes TLS Secret
- Dynamically update the Docker image version
- Apply Kubernetes manifests
- Verify rolling update
- Perform HTTPS smoke testing
- Collect diagnostics if deployment fails

## Dynamic Image Versioning

Docker images are tagged using the first seven characters of the Git commit SHA.

Example:

```text
ajith7353/wisecow:sha-a1b2c3d
ajith7353/wisecow:latest
```

Commit-based tags provide deployment traceability and support version-specific rollbacks.

## GitHub Secrets

The following repository secrets are required:

| Secret | Purpose |
|---|---|
| DOCKERHUB_USERNAME | Docker Hub authentication |
| DOCKERHUB_TOKEN | Docker Hub access token |

## Self-hosted Runner

The deployment job uses a Linux self-hosted runner with the following labels:

```text
self-hosted
linux
x64
minikube
```

The runner must have access to kubectl, the Minikube cluster and the locally generated TLS certificate files.

## Security Considerations

- Docker Hub credentials are stored in GitHub Secrets.
- TLS private keys are excluded from version control.
- HTTPS certificate verification is performed during smoke testing.
- Kubernetes resource requests and limits are configured.
- Commit-based image tags are used for deployment.
- The personal self-hosted runner should only execute trusted workflows.

## Deployment Verification

```bash
kubectl get pods
kubectl get deployment wisecow -o wide
kubectl get svc
kubectl get ingress
kubectl rollout history deployment/wisecow
```

## Rollback

```bash
kubectl rollout undo deployment/wisecow
kubectl rollout status deployment/wisecow
```

## Limitations

This implementation uses a local Minikube cluster. Automated deployment requires the self-hosted runner and Minikube to remain online.

The TLS certificate is self-signed and intended for local demonstration. TLS terminates at the Ingress controller, while internal application traffic uses HTTP.

## Original Project

https://github.com/nyrahul/wisecow

The original application and its license are retained.

## Assessment Implementation

Ajith Kumar

DevOps Assessment – AccuKnox
## Implementation and Deployment Evidence

### Docker Hub Image Tags
![Docker Hub](screenshots/dockerhub-tags.png)

### Kubernetes Pods
![Kubernetes Pods](screenshots/kubernetes-pods.png)

### Continuous Integration
![CI Success](screenshots/ci-success.png)

### Continuous Deployment
![CD Success](screenshots/cd-success.png)

### Complete CI/CD Pipeline
![Pipeline Success](screenshots/pipeline-success.png)

### HTTPS and TLS Verification
![HTTPS Verification](screenshots/https-test.png)
## Problem 2 – Automation Scripts

- System Health Monitoring
- Application Health Checker

[View implementation and documentation](automation/README.md)
