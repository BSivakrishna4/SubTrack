# SubTrack Cloud Deployment & Infrastructure Guide

This guide details how **SubTrack** fulfills **Rubric 4: Cloud Deployment and Infrastructure** (10 Marks).

---

## 📦 Deployment Models Supported

SubTrack supports three complementary deployment strategies:

1. **Docker Compose Full-Stack Orchestration** (Local / Any Cloud VM)
2. **Infrastructure as Code (IaC) with Terraform** (AWS Cloud Architecture)
3. **PaaS / Free Container Cloud Deployment** (Render / Railway / Azure App Service)

---

## Model 1: Docker Compose Full-Stack Orchestration

The root `docker-compose.yml` orchestrates all 7 components of the SubTrack architecture:

| Service | Container Name | Internal Port | Exposed Port | Role |
|---|---|:---:|:---:|---|
| **MySQL 8.0** | `subtrack-mysql` | `3306` | `3306` | Relational database with persistent volume |
| **Eureka Server** | `subtrack-eureka-server` | `8761` | `8761` | Netflix Eureka Service Discovery |
| **User Service** | `subtrack-user-service` | `8081` | Internal | Auth, BCrypt, JWT Generation |
| **Payment Service** | `subtrack-payment-service` | `8083` | Internal | Mock payment transactions |
| **Subscription Service** | `subtrack-subscription-service` | `8082` | Internal | Lifecycle, Auto Expiry, Spend Analytics |
| **API Gateway** | `subtrack-api-gateway` | `8080` | `8080` | Spring Cloud Gateway (Single Entry Point) |
| **Frontend UI** | `subtrack-frontend` | `80` | `5173`, `80` | Production React SPA served via Nginx |

### How to Run:
```bash
# 1. Package Spring Boot microservices
mvn clean package -DskipTests

# 2. Launch complete stack in detached mode
docker compose up -d --build

# 3. Check container status
docker compose ps
```

---

## Model 2: AWS Cloud Architecture via Terraform IaC

The `terraform/` directory provides complete Infrastructure as Code:

- **VPC & Subnets**: Multi-AZ public subnets with Internet Gateway.
- **Security Groups**: Granular ingress rules (ALB ➔ App ➔ MySQL).
- **Application Load Balancer**: High-availability HTTP ingress with health checking.
- **Automated Bootstrapping**: EC2 instance automatically installs Docker and registers `subtrack.service` as a systemd daemon.
- **Live Deployment URL**: Exported as an output variable `deployment_url`.

### Execution:
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

---

## Model 3: Free Cloud Deployment (Render.com / Railway.app)

If presenting a live web URL to evaluators without running AWS:

1. **Database**: Use a free managed MySQL instance on Aiven or Railway (`mysql://...`).
2. **Backend**:
   - Deploy Docker images or deploy Spring Boot jars to Render Web Services.
3. **Frontend**:
   - Deploy `frontend/` to **Vercel** or **Render Static Site**:
     - Build Command: `npm run build`
     - Output Directory: `dist`
     - Environment Variable: `VITE_API_BASE_URL=https://<your-gateway-url>`
