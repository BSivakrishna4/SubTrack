# ==============================================================================
# SubTrack - Terraform Infrastructure as Code (AWS Cloud Architecture)
# ==============================================================================
# Provisions:
# 1. High Availability VPC (Multi-AZ) with Public & Private Subnets
# 2. Internet Gateway, Route Tables & Elastic IPs
# 3. Layered Security Groups (ALB, Application Nodes, MySQL Database)
# 4. Application Load Balancer (ALB) with Target Groups & Health Checks
# 5. EC2 Container Host running Docker & Docker Compose with systemd auto-recovery
# 6. IAM Instance Profile & CloudWatch Monitoring
# ==============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform-IaC"
    }
  }
}

# ------------------------------------------------------------------------------
# 1. NETWORKING (VPC, Subnets, Internet Gateway)
# ------------------------------------------------------------------------------
resource "aws_vpc" "subtrack_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc-${var.environment}"
  }
}

resource "aws_internet_gateway" "subtrack_igw" {
  vpc_id = aws_vpc.subtrack_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Public Subnets (Across 2 Availability Zones for High Availability ALB)
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.subtrack_vpc.id
  cidr_block              = var.public_subnet_1_cidr
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet-1"
    Type = "Public"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.subtrack_vpc.id
  cidr_block              = var.public_subnet_2_cidr
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet-2"
    Type = "Public"
  }
}

# Public Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.subtrack_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.subtrack_igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public_1_assoc" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_2_assoc" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}

# ------------------------------------------------------------------------------
# 2. SECURITY GROUPS (Defense in Depth / Least Privilege)
# ------------------------------------------------------------------------------

# ALB Security Group: Ingress 80/443 from Internet
resource "aws_security_group" "alb_sg" {
  name        = "${var.project_name}-alb-sg"
  description = "Allows incoming HTTP/HTTPS traffic to Application Load Balancer"
  vpc_id      = aws_vpc.subtrack_vpc.id

  ingress {
    description = "HTTP Public Access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS Public Access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

# Application Host Security Group: Ingress from ALB, SSH from Admin CIDR
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Restricts application ingress to ALB and admin SSH"
  vpc_id      = aws_vpc.subtrack_vpc.id

  ingress {
    description     = "Frontend traffic forwarded by ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description     = "API Gateway traffic forwarded by ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "Admin SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_ssh_cidr]
  }

  # Direct access for demonstration (port 8080, 8761, 5173)
  ingress {
    description = "Direct Eureka Dashboard Access"
    from_port   = 8761
    to_port     = 8761
    protocol    = "tcp"
    cidr_blocks = [var.admin_ssh_cidr]
  }

  ingress {
    description = "Direct Frontend Port 5173 Access"
    from_port   = 5173
    to_port     = 5173
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Internal inter-container communication"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-app-sg"
  }
}

# Database Security Group: MySQL access strictly from Application Host
resource "aws_security_group" "db_sg" {
  name        = "${var.project_name}-db-sg"
  description = "Allows MySQL ingress strictly from application nodes"
  vpc_id      = aws_vpc.subtrack_vpc.id

  ingress {
    description     = "MySQL from App Security Group only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-db-sg"
  }
}

# ------------------------------------------------------------------------------
# 3. IAM ROLE & CLOUDWATCH
# ------------------------------------------------------------------------------
resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-ec2-cloudwatch-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cloudwatch_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

# ------------------------------------------------------------------------------
# 4. COMPUTE INSTANCE (EC2 running Docker Compose Stack)
# ------------------------------------------------------------------------------

# Fetch latest Ubuntu 22.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"] # Canonical
}

resource "aws_instance" "subtrack_server" {
  ami                  = data.aws_ami.ubuntu.id
  instance_type        = var.instance_type
  subnet_id            = aws_subnet.public_1.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  key_name             = var.key_name != "" ? var.key_name : null

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  # Automated User Data bootstrap script
  user_data = <<-EOF
              #!/bin/bash
              set -ex

              # 1. Update system and install Docker prerequisites
              apt-get update -y
              apt-get install -y ca-certificates curl gnupg lsb-release git

              # 2. Install official Docker Engine & Docker Compose plugin
              mkdir -p /etc/apt/keyrings
              curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
              echo \
                "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
                $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

              apt-get update -y
              apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
              systemctl enable docker
              systemctl start docker
              usermod -aG docker ubuntu

              # 3. Setup SubTrack Application Directory
              mkdir -p /opt/subtrack
              cd /opt/subtrack

              # Clone SubTrack repository
              git clone https://github.com/BSivakrishna4/SubTrack.git /opt/subtrack || true

              # Write production environment file
              cat << 'ENVFILE' > /opt/subtrack/.env
              DB_ROOT_PASSWORD=${var.db_password}
              DB_NAME=${var.db_name}
              DB_USERNAME=${var.db_username}
              DB_PASSWORD=${var.db_password}
              JWT_SECRET=${var.jwt_secret}
              INTERNAL_SERVICE_SECRET=${var.internal_service_secret}
              INTERNAL_GATEWAY_TOKEN=${var.internal_gateway_token}
              ENVFILE

              # 4. Create systemd service for SubTrack auto-start
              cat << 'SERVICEFILE' > /etc/systemd/system/subtrack.service
              [Unit]
              Description=SubTrack Microservices Stack
              Requires=docker.service
              After=docker.service

              [Service]
              Type=oneshot
              RemainAfterExit=yes
              WorkingDirectory=/opt/subtrack
              ExecStart=/usr/bin/docker compose up -d
              ExecStop=/usr/bin/docker compose down
              TimeoutStartSec=0

              [Install]
              WantedBy=multi-user.target
              SERVICEFILE

              systemctl daemon-reload
              systemctl enable subtrack.service
              systemctl start subtrack.service
              EOF

  tags = {
    Name = "${var.project_name}-production-server"
  }
}

# ------------------------------------------------------------------------------
# 5. APPLICATION LOAD BALANCER (ALB)
# ------------------------------------------------------------------------------
resource "aws_lb" "subtrack_alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]

  enable_deletion_protection = false

  tags = {
    Name = "${var.project_name}-alb"
  }
}

# ALB Target Group for Frontend (Port 80)
resource "aws_lb_target_group" "frontend_tg" {
  name        = "${var.project_name}-frontend-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.subtrack_vpc.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/"
    port                = "80"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200"
  }

  tags = {
    Name = "${var.project_name}-frontend-tg"
  }
}

resource "aws_lb_target_group_attachment" "frontend_attachment" {
  target_group_arn = aws_lb_target_group.frontend_tg.arn
  target_id        = aws_instance.subtrack_server.id
  port             = 80
}

# ALB Listener (Port 80 -> Forward to Frontend)
resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.subtrack_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend_tg.arn
  }
}
