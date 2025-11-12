# Task #5 – Automate Deployment with GitHub Actions + Terraform

This repository contains the deliverables for **Task #5 – Automate Deployment with GitHub Actions + Terraform**.  
It packages a Strapi v5 application, builds a Docker image, provisions AWS infrastructure with Terraform, and deploys the container to an EC2 instance through GitHub Actions.

## 📁 Project Structure

```
Task5-Harsh/
├── strapi-app/              # Strapi v5 (TypeScript) project scaffold
│   ├── package.json
│   ├── src/
│   ├── config/
│   ├── public/
│   └── .env.example
├── Dockerfile               # Builds Strapi image (Node.js 20 on Alpine)
├── docker-compose.yml       # Local testing helper
├── terraform/               # Terraform IaC (AWS provider)
│   ├── main.tf              # Security group + EC2 instance + user data
│   ├── variables.tf         # Inputs (region, key_name, instance_type)
│   ├── outputs.tf           # Public IP/DNS, instance IDs
│   └── terraform.tfvars.example
├── .github/
│   └── workflows/
│       ├── ci.yml           # CI workflow (Docker build + push)
│       └── cd.yml           # CD workflow (Terraform apply + SSH deploy)
└── README.md
```

## 🎯 Task Goals (Recap)

- Provision AWS infrastructure for Strapi via Terraform.
- Containerize Strapi and publish the image to Docker Hub.
- Automate CI (build & push) and CD (Terraform apply + SSH deployment) using GitHub Actions.
- Keep the setup reproducible so the project can be cloned, configured, and pushed to GitHub as-is.

## 🚀 Features

- **Strapi Application**: Latest Strapi v5 skeleton with SQLite (through `better-sqlite3`).
- **Docker Containerization**: Node.js 20 Alpine base image with native build tooling baked in.
- **Terraform Infrastructure**: Security group + Ubuntu EC2 + Docker runtime bootstrap.
- **GitHub Actions CI/CD**: End-to-end automation for image build, infra provisioning, and deployment.
- **SSH Deployment**: GitHub runner securely logs into EC2, pulls image, and restarts container.

## 🛠️ Prerequisites

Before running this project, ensure you have:

1. **AWS Account** with appropriate permissions
2. **Docker Hub Account** for container registry
3. **GitHub Repository** with Actions enabled
4. **AWS Key Pair** created in `ap-south-1` region (or update `terraform/variables.tf`)
5. **Terraform** installed locally (for manual testing)

## ⚙️ Setup Instructions

### 1. Configure GitHub Secrets

Add the following secrets to your GitHub repository:

| Secret Name | Description | Example |
|-------------|-------------|---------|
| `DOCKER_USERNAME` | Your Docker Hub username | `your-dockerhub-username` |
| `DOCKER_PASSWORD` | Your Docker Hub password/token | `your-dockerhub-password` |
| `AWS_ACCESS_KEY_ID` | AWS Access Key ID | `AKIA...` |
| `AWS_SECRET_ACCESS_KEY` | AWS Secret Access Key | `your-secret-key` |
| `EC2_KEY_NAME` | AWS Key Pair name | `my-key-pair` |
| `EC2_SSH_KEY` | Private key content for SSH access | `-----BEGIN RSA PRIVATE KEY-----...` |
| `EC2_HOST` | Optional: Public IP/DNS of EC2 to deploy to | `13.234.x.x` |

### 2. Update Terraform Variables / tfvars

Edit `terraform/variables.tf` (or copy `terraform/terraform.tfvars.example` to `terraform.tfvars`) and set your key pair:

```hcl
variable "key_name" {
  description = "Name of the AWS key pair to use for EC2 instance"
  type        = string
  default     = "your-actual-key-pair-name"  # Replace with your key pair name
}
```

### 3. Local Development

#### Run Strapi Locally with Docker Compose

```bash
# Clone the repository
git clone <your-repo-url>
cd Task5-Harsh

# Build and run with Docker Compose
docker-compose up --build

# Access Strapi at http://localhost:1337
```

#### Manual Terraform Deployment

```bash
# Navigate to terraform directory
cd terraform

# Initialize Terraform
terraform init

# Plan the deployment
terraform plan -var="key_name=your-key-pair-name"

# Apply the configuration
terraform apply -var="key_name=your-key-pair-name"

# Get the public IP
terraform output instance_public_ip
```

> **Important:** State files (`terraform.tfstate`, `terraform.tfstate.backup`) should never be committed.  
> `.gitignore` already excludes them; run `git rm --cached terraform/terraform.tfstate*` if they were previously tracked.

## 🔄 CI/CD Workflow

### CI Workflow (`ci.yml`)

**Trigger**: Push to `Task5-Harsh` branch or pull requests

**Actions**:
1. Checkout code
2. Set up Docker Buildx
3. Login to Docker Hub
4. Build and push Docker image with tags:
   - `latest` (for main branch)
   - `branch-name` (for feature branches)
   - `sha-hash` (for specific commits)

### CD Workflow (`cd.yml`)

**Trigger**: Manual workflow dispatch

**Actions**:
1. Checkout code
2. Configure AWS credentials
3. Setup Terraform
4. Initialize and apply Terraform configuration
5. Determine deployment host:
   - If `EC2_HOST` secret is set, uses that value
   - Else, reads Terraform output `instance_public_ip`
6. Setup SSH key
7. Deploy Strapi container via SSH:
   - Stop existing container
   - Pull latest image
   - Run new container
8. Health check
9. Output deployment information

### How the automation fits together

- **Source → Image (CI):** Every push builds the Strapi Docker image (`node:20-alpine` base) and pushes it to Docker Hub using tags generated by `docker/metadata-action`.
- **Image → Infrastructure (CD):** A manual dispatch initializes Terraform, applies changes, and returns the EC2 IP.
- **Infrastructure → App:** The workflow logs into EC2 via SSH (using the private key secret), pulls the freshly pushed image, and restarts the container.
- **Observability:** A simple health check probes `http://<EC2-IP>:1337/admin` to confirm the deployment.

## 🌐 Accessing the Application

After successful deployment:

- **Strapi Admin Panel**: `http://<EC2-PUBLIC-IP>:1337/admin`
- **API Endpoint**: `http://<EC2-PUBLIC-IP>:1337/api`

## 📋 Manual Deployment Steps

If you need to deploy manually:

1. **Build and push Docker image**:
   ```bash
   docker build -t your-username/strapi-app:latest .
   docker push your-username/strapi-app:latest
   ```

2. **Deploy infrastructure**:
   ```bash
   cd terraform
   terraform apply -var="key_name=your-key-pair-name"
   ```

3. **Deploy application**:
   ```bash
   # SSH into EC2
   ssh -i your-key.pem ubuntu@<EC2-PUBLIC-IP>
   
   # Pull and run container
   docker pull your-username/strapi-app:latest
   docker run -d --name strapi-app -p 1337:1337 your-username/strapi-app:latest
   ```

## 🔧 Customization

### Environment Variables

Update `strapi-app/.env.example` and create `.env` file for local development:

```env
# Database
DATABASE_CLIENT=sqlite
DATABASE_FILENAME=.tmp/data.db

# App
HOST=0.0.0.0
PORT=1337
APP_KEYS=your-app-keys
API_TOKEN_SALT=your-api-token-salt
ADMIN_JWT_SECRET=your-admin-jwt-secret
TRANSFER_TOKEN_SALT=your-transfer-token-salt
JWT_SECRET=your-jwt-secret
```

### AWS Configuration

- **Region**: Default is `ap-south-1` (Mumbai)
- **Instance Type**: Default is `t2.micro`
- **AMI**: Latest Ubuntu 22.04 LTS

### Docker Configuration

- **Base Image**: `node:20-alpine`
- **Port**: `1337`
- **Command**: `npm run develop`

## 🐛 Troubleshooting

### Common Issues

1. **Terraform fails with key pair error**:
   - Ensure the key pair exists in the correct AWS region
   - Verify the key name in `terraform/variables.tf`

2. **Docker build fails**:
   - Check if all required files are present
   - Verify Dockerfile syntax

3. **SSH connection fails**:
   - Ensure EC2 security group allows SSH (port 22)
   - Verify the SSH key format in GitHub secrets

4. **Strapi not accessible**:
   - Check if security group allows port 1337
   - Verify container is running: `docker ps`

### Logs

- **GitHub Actions**: Check the Actions tab in your repository
- **EC2 Container**: `ssh ubuntu@<IP> && docker logs strapi-app`
- **Terraform**: Check the output of `terraform apply`

### Switching AWS Accounts (Local Workflow)

If you change the AWS account you are using locally:

1. Reconfigure credentials:
   ```powershell
   aws configure
   ```
2. Clear cached Terraform provider/auth data:
   ```powershell
   cd terraform
   Remove-Item -Recurse -Force .terraform -ErrorAction SilentlyContinue
   Remove-Item .terraform.lock.hcl -ErrorAction SilentlyContinue
   terraform init -reconfigure
   ```
3. Double-check identity:
   ```powershell
   aws sts get-caller-identity
   ```
4. Update GitHub Secrets (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `EC2_KEY_NAME`) to match the new account.

## 📚 Additional Resources

- [Strapi Documentation](https://docs.strapi.io/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Docker Documentation](https://docs.docker.com/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test locally with Docker Compose
5. Push to your fork
6. Create a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

**Note**: Remember to replace all placeholder values (like `<your-dockerhub-username>`, `<ami-id>`, `<your-key-name>`) with your actual values before running the project.
