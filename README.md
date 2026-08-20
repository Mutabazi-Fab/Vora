# Vora - Peer-to-Peer (P2P) Mobility Platform

> **Rwanda's Premier Peer-to-Peer Transportation & Ride-Sharing Network in Kigali**

![Java](https://img.shields.io/badge/Java-17%2B-007396?style=for-the-badge&logo=java&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-3.x-6DB33F?style=for-the-badge&logo=spring-boot&logoColor=white)
![React](https://img.shields.io/badge/React-18.x-61DAFB?style=for-the-badge&logo=react&logoColor=black)
![Vite](https://img.shields.io/badge/Vite-5.x-646CFF?style=for-the-badge&logo=vite&logoColor=white)
![Flutter Spec](https://img.shields.io/badge/Flutter-Mobile_Spec-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Location](https://img.shields.io/badge/Location-Kigali%2C_Rwanda-E50914?style=for-the-badge&logo=googlemaps&logoColor=white)

---

## Table of Contents
- [Executive Summary](#executive-summary)
- [Key Platform Features](#key-platform-features)
- [System Architecture](#system-architecture)
- [Design System & Theme](#design-system--theme)
- [Quick Start & Installation](#quick-start--installation)
  - [Prerequisites](#prerequisites)
  - [1. Backend Setup (Spring Boot)](#1-backend-setup-spring-boot)
  - [2. Web Frontend Setup (React + Vite)](#2-web-frontend-setup-react--vite)
- [REST API Endpoints Overview](#rest-api-endpoints-overview)
- [Flutter Mobile Specification](#flutter-mobile-specification)
- [Safety & Emergency System](#safety--emergency-system)
- [License & Authors](#license--authors)

---

## Executive Summary

**Vora** is an end-to-end Peer-to-Peer (P2P) ride-sharing and urban mobility ecosystem designed specifically for the transportation landscape of Kigali, Rwanda. 

The platform bridges passengers with local **Moto Riders** and **Car Owners**, providing real-time proximity dispatching, dynamic fare calculation, localized payment support (MTN Mobile Money, Airtel Money, and Cash), AI-assisted driver verification, and instant emergency beacon safety systems.

---

## Key Platform Features

### Dual-Mode User System
- **Single Account Seamless Switch**: Users can switch between **Passenger Mode** and **Driver Mode** instantly without re-authenticating.
- **Referral Rewards Engine**: Integrated referral code generator (`VORA-XXXX`). Passengers earn 1,000 RWF and drivers earn 2,000 RWF per invite.

### Passenger Experience
- **Landmark-Based Booking**: Pickup and destination inputs with Kigali landmark suggestions (e.g. *Kimironko Market*, *Kigali Heights*, *Downtown Nyarugenge*, *Remera*, *Kacyiru*).
- **Vehicle Choice**: Select between **Moto Rider** and **Car Owner**.
- **Live Fare Estimator**: Instant fare calculation based on distance and vehicle tier.
- **Trip Status Tracker**: Real-time polling (`REQUESTED` -> `ACCEPTED` -> `ARRIVED` -> `IN_PROGRESS` -> `COMPLETED`).
- **Interactive Ratings & Feedback**: 5-star rating system with written feedback reviews.

### Driver Experience & Verification
- **Online / Offline Availability Toggle**: One-tap toggle to start receiving incoming passenger ride requests.
- **Multi-Step Document Upload**: Upload National ID, Driving License, Insurance, Registration, and Selfie.
- **AI-Powered Pre-Check & Owner Verification**: Automated document verification checks and vehicle owner permission workflows.
- **Work Schedule Planner**: Hourly availability grid for scheduling preferred driving shifts.

### Dashboard Analytics
- **Passenger Metrics**: Rides taken, weekly spending (RWF), monthly spending (RWF), and recent ride history logs.
- **Driver Metrics**: Completed trips, weekly earnings (RWF), monthly earnings (RWF), and recent trip receipts.

---

## System Architecture

```mermaid
graph TD
    subgraph Client Layer
        A[React Web Application - Vora-FE]
        B[Flutter Mobile App - Android/iOS Spec]
    end

    subgraph API & Application Layer
        C[Spring Boot REST Service - Vora-BE]
        D[Auth & Role Controller]
        E[Trip Engine Service]
        F[Driver Profile Verification]
        G[Zone Density Engine]
    end

    subgraph Data Layer
        H[(H2 / PostgreSQL Database)]
    end

    A -- REST API / JSON --> C
    B -- REST API / JSON --> C
    C --> D
    C --> E
    C --> F
    C --> G
    D --> H
    E --> H
    F --> H
    G --> H
```

### Repository Structure
```
Vora-App/
├── Vora-BE/                     # Spring Boot Java REST Backend Service
│   ├── src/main/java/com/vora/  # Controllers, Services, Models, DTOs
│   ├── src/main/resources/      # application.properties & database configuration
│   └── pom.xml                  # Maven Dependencies
├── Vora-FE/                     # React + Vite Web Frontend
│   ├── src/
│   │   ├── App.jsx              # Main Dashboard Component & State Management
│   │   ├── App.css              # Forest Teal & Light Mint Glassmorphic CSS Theme
│   │   └── main.jsx             # React DOM Entrypoint
│   ├── package.json             # NPM Package Manifest
│   └── vite.config.js           # Vite Proxy Configuration (/api -> :8080)
└── VORA_MOBILE_FLUTTER_SPEC.md  # Technical Specification for Mobile App
```

---

## Design System & Theme

Vora utilizes a curated **Light Mint & Forest Teal** color palette with modern glassmorphism UI cards:

- **Forest Teal (Primary)**: `#163832` / `#051f20`
- **Emerald Accent**: `#3e8e57` / `#2d6a4f`
- **Light Mint Background**: `#daf1de` / `#f0f7f2`
- **Danger / SOS Red**: `#e63946`
- **Typography**: `Outfit` / `Inter` sans-serif fonts

---

## Quick Start & Installation

### Prerequisites
Make sure you have the following installed on your machine:
- **Java Development Kit (JDK 17+)**
- **Apache Maven 3.8+**
- **Node.js (v18+) & NPM**
- **Git**

---

### 1. Backend Setup (Spring Boot)

1. Open a terminal and navigate to the backend folder:
   ```bash
   cd Vora-BE
   ```

2. Run the Spring Boot application using Maven:
   ```bash
   mvn spring-boot:run
   ```

3. The REST API backend will start at: `http://localhost:8080`

---

### 2. Web Frontend Setup (React + Vite)

1. Open a new terminal window and navigate to the frontend folder:
   ```bash
   cd Vora-FE
   ```

2. Install the required Node.js dependencies:
   ```bash
   npm install
   ```

3. Start the local Vite development server:
   ```bash
   npm run dev
   ```

4. Open your browser and navigate to: `http://localhost:5173`

---

## REST API Endpoints Overview

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/auth/register` | Register a new Passenger or Driver account |
| `POST` | `/api/auth/login` | Sign in with Email and Password |
| `GET` | `/api/auth/users/{id}` | Fetch user profile details and referral credit balance |
| `POST` | `/api/auth/users/{id}/switch-mode` | Toggle user mode (`PASSENGER` or `DRIVER`) |
| `POST` | `/api/drivers/{userId}/submit-docs` | Upload driver verification documents |
| `POST` | `/api/drivers/profiles/{id}/ai-check` | Trigger AI pre-check verification |
| `POST` | `/api/drivers/{id}/online` | Toggle driver Online/Offline availability status |
| `POST` | `/api/trips/request` | Request a new Moto or Car ride |
| `GET` | `/api/trips/{tripId}` | Poll trip updates, driver location, and status |
| `POST` | `/api/trips/{tripId}/accept` | Driver accepts an active ride request |
| `POST` | `/api/trips/{tripId}/complete` | Mark trip as completed and process fare |
| `POST` | `/api/trips/{tripId}/emergency` | Trigger SOS Emergency Beacon alert |
| `POST` | `/api/trips/{tripId}/rate/driver` | Rate driver out of 5 stars with review |
| `GET` | `/api/zones/availability` | Fetch Kigali landmark vehicle density counts |

---

## Flutter Mobile Specification

A complete cross-platform mobile application specification is documented in **[`VORA_MOBILE_FLUTTER_SPEC.md`](./VORA_MOBILE_FLUTTER_SPEC.md)**.

### Features covered in Mobile Spec:
- Dual-mode passenger & driver state management using `flutter_bloc` / `riverpod`.
- Dio HTTP client configured with JWT interceptors.
- Real-time GPS location tracking and polyline map overlays using `google_maps_flutter` & `geolocator`.
- 14-Day step-by-step mobile implementation roadmap.

---

## Safety & Emergency System

Safety is a core pillar of the Vora platform:
- **Instant SOS Beacon**: Passengers and Drivers can tap the **SOS Emergency** button during an active trip.
- **Automated Dispatch Alert**: Immediately triggers a high-priority alert system simulating local police and emergency responder notifications with exact GPS coordinates.

---

## License & Authors

Developed by **Fabrice Mutabazi** & the Vora Engineering Team.

Distributed under the MIT License. See `LICENSE` for details.
