# SubTrack – Terraform Infrastructure as Code (IaC)

This directory contains the production-grade **Terraform Infrastructure as Code (IaC)** configuration for deploying the **SubTrack** microservices architecture on **Amazon Web Services (AWS)**.

---

## 🏛️ Architecture Overview

The Terraform configuration automatically provisions:

1. **Virtual Private Cloud (VPC)**: Custom `10.0.0.0/16` isolated network with DNS hostname support.
2. **Multi-AZ Public Subnets**: Across 2 Availability Zones (`ap-south-1a`, `ap-south-1b`) for high-availability traffic routing.
3. **Internet Gateway & Route Tables**: Configured for secure ingress and egress routing.
4. **Defense-in-Depth Security Groups**:
   - `subtrack-alb-sg`: Public ingress on HTTP (`80`) and HTTPS (`443`).
   - `subtrack-app-sg`: Restricts container traffic strictly to requests forwarded by the ALB and admin SSH.
   - `subtrack-db-sg`: Isolates MySQL (`3306`) strictly to traffic originating from the Application Security Group.
5. **Application Load Balancer (ALB)**: Public-facing ALB with health check path (`/`) and automatic target routing.
6. **EC2 Container Host**: Ubuntu 22.04 LTS instance with an automated `user_data` bootstrap script that:
   - Installs Docker Engine, Docker Buildx, and Docker Compose plugin.
   - Clones SubTrack and prepares the `.env` configuration.
   - Registers a `systemd` service (`subtrack.service`) for automatic container startup upon system reboots.
   - Executes `docker compose up -d` for seamless orchestration.
7. **CloudWatch Monitoring**: Integrated IAM instance profile with `CloudWatchAgentServerPolicy`.

---

## 🚀 Deployment Instructions

### Prerequisites
- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) (>= 1.5.0)
- AWS CLI configured with valid credentials (`aws configure`)

### 1. Initialize Terraform
```bash
cd terraform
terraform init
```

### 2. Configure Variables
Copy the template and supply your customized variables:
```bash
cp terraform.tfvars.example terraform.tfvars
```

### 3. Review Execution Plan
```bash
terraform plan
```

### 4. Apply & Provision Infrastructure
```bash
terraform apply -auto-approve
```

### 5. Access Outputs
Once provisioning completes, Terraform prints the live access URLs:
```bash
Outputs:

deployment_url         = "http://subtrack-alb-123456789.ap-south-1.elb.amazonaws.com"
server_public_ip       = "13.233.xx.xx"
api_gateway_direct_url = "http://13.233.xx.xx:8080"
eureka_dashboard_url   = "http://13.233.xx.xx:8761"
ssh_login_command      = "ssh -i <your-key.pem> ubuntu@13.233.xx.xx"
```

---

## 🧹 Teardown (Clean Up Resources)
To destroy all provisioned cloud infrastructure and avoid ongoing cloud costs:
```bash
terraform destroy -auto-approve
```
