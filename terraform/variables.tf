# ==============================================================================
# SubTrack Terraform Variables Configuration
# ==============================================================================

variable "aws_region" {
  description = "AWS Region to deploy resources"
  type        = string
  default     = "ap-south-1" # Mumbai (Asia Pacific)
}

variable "environment" {
  description = "Deployment environment name (e.g., production, staging, dev)"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Project name prefix for tagging and naming resources"
  type        = string
  default     = "subtrack"
}

variable "vpc_cidr" {
  description = "CIDR block for the SubTrack VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  description = "CIDR block for Public Subnet 1 (AZ-a)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  description = "CIDR block for Public Subnet 2 (AZ-b)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for running the containerized microservices stack"
  type        = string
  default     = "t3.medium" # 2 vCPU, 4GB RAM (ideal for Spring Boot microservices + MySQL + React)
}

variable "key_name" {
  description = "Optional AWS EC2 Key Pair name for SSH debugging"
  type        = string
  default     = ""
}

variable "admin_ssh_cidr" {
  description = "Allowed CIDR block for admin SSH and direct debugging"
  type        = string
  default     = "0.0.0.0/0"
}

variable "db_name" {
  description = "MySQL database name"
  type        = string
  default     = "subtrack_db"
}

variable "db_username" {
  description = "MySQL application username"
  type        = string
  default     = "subtrack"
}

variable "db_password" {
  description = "MySQL database password"
  type        = string
  default     = "SubTrackSecurePassword2026!"
  sensitive   = true
}

variable "jwt_secret" {
  description = "256-bit cryptographically secure secret for JWT signing and verification"
  type        = string
  default     = "subtrackSecretKeyForJwtTokenGenerationMustBe256BitsLong!"
  sensitive   = true
}

variable "internal_service_secret" {
  description = "Shared secret for inter-microservice Feign client communication"
  type        = string
  default     = "internalServiceAuthSecretKeySubTrack2026Secure"
  sensitive   = true
}

variable "internal_gateway_token" {
  description = "Verification token injected by Gateway to authenticate downstream microservice requests"
  type        = string
  default     = "internalGatewayVerificationTokenSubTrack2026"
  sensitive   = true
}
