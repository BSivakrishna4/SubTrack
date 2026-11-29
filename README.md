# SubTrack - Subscription Management System

A full-stack web application built using **Spring Boot Microservices** and **React** to help users track, manage, and monitor their recurring digital subscriptions (Netflix, Spotify, Prime, etc.) and avoid over-budget spending.

---

## 📌 Features

- **User Authentication**: Secure signup and login using BCrypt password hashing and JWT tokens.
- **Subscription Management**: Add, view, edit, and cancel subscriptions with billing cycles (Monthly, Quarterly, Yearly).
- **Budget Alerts & Spending Analytics**: Set a monthly budget and view a visual spending progress bar with automatic alerts when expenses exceed the limit.
- **Mock Payment Processing**: Simulated payment transactions with unique transaction reference IDs.
- **Automated Expiry Scheduler**: Background task that automatically detects and flags expired subscriptions.
- **Clean Responsive Dashboard**: User-friendly React interface with status filters and alerts.

---

## 🏗️ Architecture

The backend is built as a set of decoupled Spring Boot microservices registered with Netflix Eureka:

| Microservice | Port | Description |
| :--- | :---: | :--- |
| **Eureka Server** | `8761` | Service discovery and registration |
| **API Gateway** | `8080` | Central entry point and routing |
| **User Service** | `8081` | User registration, authentication & JWT |
| **Subscription Service** | `8082` | Subscriptions, plans, and budget analytics |
| **Payment Service** | `8083` | Mock payment transactions |
| **Frontend UI** | `5173` | React + Vite Single Page Application |

---

## 💻 Tech Stack

- **Frontend**: React, Vite, Tailwind CSS, Axios
- **Backend**: Java 21, Spring Boot, Spring Cloud (Eureka Discovery, Spring Cloud Gateway, OpenFeign)
- **Security**: JWT (JSON Web Tokens), Spring Security
- **Database**: MySQL, Spring Data JPA / Hibernate
- **Deployment**: Vercel (Frontend), Docker

---

## 🚀 How to Run the Project

### Prerequisites
- Java 21 JDK
- MySQL Server (Port 3306)
- Node.js (v18+)

### 1. One-Click Startup (Windows)
Double-click **`start-all.bat`** in the project root folder.  
This automatically starts Eureka Server, User Service, Payment Service, Subscription Service, and API Gateway.

### 2. Start Frontend
```bash
cd frontend
npm install
npm run dev
```
Open **`http://localhost:5173`** in your browser.

---

## 🌐 Live Demo
- **Frontend URL**: [https://sub-track-orpin.vercel.app](https://sub-track-orpin.vercel.app)
- **Demo Account**: `demo@gmail.com` / `password123`
