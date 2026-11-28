# 🎓 SubTrack – Final Review (Review 3) Demonstration & Viva Guide
**Score Goal**: 50 / 50 Marks (10/10 across all 5 Rubrics)

---

## 🧭 Part 1: Step-by-Step Live Demonstration Script (5-Minute Walkthrough)

Follow this exact order when presenting to the evaluator/faculty:

### 1. Show the Architecture & Microservices Discovery (1 Minute)
* **What to open**: Browser at `http://localhost:8761` (Eureka Dashboard).
* **What to say**:
  > *"SubTrack is built on a scalable microservices architecture using Spring Cloud and Java 21. As you can see on the Eureka Discovery Dashboard, all microservices are registered dynamically: the API Gateway on port 8080, User Service on 8081, Subscription Service on 8082, and Payment Service on 8083."*

### 2. Demonstrate Secure Authentication & Gateway Routing (1 Minute)
* **What to open**: `http://localhost:5173` (or your live deployment URL).
* **What to do**:
  1. Click **Sign In** and log in with your credentials.
  2. Open Developer Tools (F12) ➔ Network tab to show the `/api/auth/login` request.
* **What to say**:
  > *"All frontend requests pass through our Spring Cloud API Gateway on port 8080. Upon login, the User Service validates the encrypted password using BCrypt and issues a signed HMAC-SHA256 JWT token. The API Gateway inspects this token via an AuthenticationFilter, sanitizes client headers, and forwards requests to internal microservices with an internal gateway security token."*

### 3. Demonstrate Plan Catalog & Mock Payment Flow (1 Minute)
* **What to do**:
  1. Navigate to the **Plans** page.
  2. Select an active plan and click **Subscribe / Pay Now**.
  3. Show the mock payment processing modal and successful transaction reference generation (`TXN-...`).
* **What to say**:
  > *"When a user subscribes, the Subscription Service uses an OpenFeign client to securely communicate with the Payment Service. The Payment Service processes the transaction, returns a unique transaction reference, and the subscription state transitions to ACTIVE with computed start and expiry dates."*

### 4. ⭐ Highlight the New Feature: Monthly Spending Analytics & Budget Alert (1.5 Minutes)
* **What to do**:
  1. Navigate to the **Dashboard**.
  2. Point to the **Monthly Spending Analytics** card.
  3. Show:
     - **Total Monthly Spend**: Point out that it dynamically converts plans (e.g. 30-day = price/1, 90-day = price/3, 365-day = price/12) strictly for ACTIVE subscriptions.
     - **Projected Annual Spend**: Monthly Spend × 12.
     - **Budget Usage Progress Bar**: Percentage utilized and remaining budget.
  4. Click **Edit Budget**, change the budget (e.g. to ₹500 or ₹1,000), click **Save**, and show the progress bar dynamically recalculating in real time!
* **What to say**:
  > *"As our innovative domain-relevant new feature for Review 3, we implemented Monthly Spending Analytics & Budget Alert. It dynamically calculates the user's equivalent monthly and annual expenditure from active subscriptions, supports user-defined monthly budgets stored in a dedicated UserBudget JPA entity, and features visual progress tracking with real-time over-budget alerts."*

### 5. Demonstrate Automated Expiry & Email Notifications (30 Seconds)
* **What to say**:
  > *"The system includes an automated background cron job using Spring `@Scheduled` in the Subscription Service. It automatically scans subscription expiry dates every minute, transitions expired subscriptions to EXPIRED status, and dispatches automated 7-day, 3-day, and expiration alert emails to subscribers via JavaMailSender."*

### 6. Show Cloud Infrastructure & Terraform IaC (30 Seconds)
* **What to show**: Open `docker-compose.yml` and `terraform/main.tf` in VS Code / IDE.
* **What to say**:
  > *"For Rubric 4, all services and the React frontend are containerized with multi-stage Docker builds and orchestrated in `docker-compose.yml`. Furthermore, we created production Terraform Infrastructure as Code in `terraform/main.tf` that provisions a high-availability AWS VPC, Multi-AZ subnets, 3-tier Security Groups, Application Load Balancers, and EC2 instances."*

---

## ❓ Part 2: Top Viva Questions & Answers (Faculty FAQ)

#### Q1: Why did you use Spring Cloud API Gateway instead of calling microservices directly?
> **Answer**: *"API Gateway provides a single entry point for client applications. It decouples the client from internal service hostnames, enforces centralized CORS and JWT authentication, load-balances requests across instances using `lb://`, and ensures internal microservice ports are not exposed directly to the public internet."*

#### Q2: How does inter-service communication work between Subscription Service and Payment/User Service?
> **Answer**: *"We use declarative Spring Cloud OpenFeign clients (`PaymentClient` and `UserClient`). OpenFeign integrates natively with Eureka service discovery, resolving the target instance dynamically without hardcoded IP addresses, and passes security headers like `X-Internal-Service-Secret` for authenticated communication."*

#### Q3: How do you prevent users from tampering with subscription or payment data?
> **Answer**: *"First, all passwords are encrypted using BCrypt with salt rounds. Second, all protected endpoints require an HMAC-SHA256 signed JWT Bearer token. Third, the API Gateway sanitizes client headers to strip spoofed headers like `X-User-Id` before injecting verified identity headers from the validated token. Fourth, database entities enforce user isolation so users can only view and modify their own subscriptions and budgets."*

#### Q4: How does the new Monthly Spending Analytics calculate costs for non-monthly plans?
> **Answer**: *"It converts each plan to its exact monthly equivalent: plans up to 74 days are evaluated as 1 month (price / 1), quarterly plans (75–299 days) are divided by 3 (price / 3), and annual plans (300+ days) are divided by 12 (price / 12). Only subscriptions with status `ACTIVE` belonging to the authenticated user are summed, strictly excluding `EXPIRED` or `CANCELLED` subscriptions."*

#### Q5: What is the purpose of Terraform in your project?
> **Answer**: *"Terraform serves as Infrastructure as Code (IaC). Instead of manually configuring cloud servers in the AWS Console, our Terraform scripts (`main.tf`, `variables.tf`) automatically provision the VPC, subnets across availability zones, security groups, application load balancer, and EC2 container hosts with an automated `user_data` bootstrap script in a repeatable, production-grade manner."*

---

## 🗣️ Part 3: Individual Contribution Pitch (60 Seconds)

When asked: *"What was your individual contribution to the project?"*

> *"In this project, I took end-to-end ownership of:
> 1. **Core Microservices Architecture**: Implementing and configuring Eureka service discovery, Spring Cloud API Gateway, and OpenFeign inter-service communication.
> 2. **Security & Authentication**: Implementing BCrypt password hashing, HMAC-SHA256 JWT generation, token expiration handling, and Gateway pre-filters.
> 3. **The New Feature**: Architecting the **Monthly Spending Analytics & Budget Alert** feature end-to-end—creating the `UserBudget` JPA entity, building REST APIs for dynamic spend calculations, and integrating the responsive UI card with budget usage progress bars.
> 4. **Cloud Infrastructure & Testing**: Writing Dockerfiles, full-stack `docker-compose.yml`, Terraform IaC scripts for AWS deployment, and JUnit 5 unit/security test suites."*
