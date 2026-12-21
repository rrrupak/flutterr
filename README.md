# The Mobile Chapter

**Second-hand phones. First-class quality.**

A full-stack, cross-platform Flutter e-commerce and service application built for **The Mobile Chapter**, powered by Firebase Authentication and Cloud Firestore with real-time multi-device synchronization.

- **Website:** [https://themobilechapter.com/](https://themobilechapter.com/)
- **Instagram:** [@the_mobile_chapter](https://www.instagram.com/the_mobile_chapter/)
- **Contact:** +91 80079 31662

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Firebase Configuration & Admin Setup](#firebase-configuration--admin-setup)
- [Available Coupon Codes](#available-coupon-codes)
- [Production Checklist](#production-checklist)
- [Notes](#notes)

---

## Overview

**The Mobile Chapter** brings buying, selling, repairing, and sourcing tech into a single application. Customers can browse inspected pre-owned, refurbished, and brand-new devices with transparent condition details, while store administrators manage inventory, orders, and service requests in real time from a dedicated portal.

---

## Key Features

### Dual Role-Based Login Portal
- Separate **Customer** (Sign In / Create Account) and **Business Admin** login flows.
- Secured with **Firebase Authentication** and role-based access control stored in Cloud Firestore.

### Customer Storefront
- **Product Catalog:** Browse pre-owned, refurbished, and brand-new smartphones, laptops, audio gear, wearables, and accessories.
- **Transparency & Quality Badges:** 4-point inspection checklists accompanied by battery health, condition grade, and warranty badges.
- **Discovery & Personalization:** Live search, category/attribute filtering, and cloud-synced wishlist.
- **Cart & Coupons:** Persistent shopping cart with built-in promo code support (`CHAPTER10`, `SAVE10`).
- **Checkout (Sandbox Mode):** Multi-method checkout supporting UPI, Credit/Debit Card, Net Banking, No-Cost EMI, and Cash on Delivery (COD).
- **Order Tracking:** Live status updates synced directly from the admin portal.
- **Service Requests:** Dedicated forms to book mobile repair services or submit custom device sourcing requests.

### Business Admin Portal
- **Live Dashboard:** Real-time revenue tracking, KPI metrics, and inventory breakdown.
- **Inventory Management:** Full CRUD (Create, Read, Update, Delete) operations for products and catalog items.
- **Order Management:** Review incoming orders and push live status updates to customers.
- **Service Queue:** Manage and respond to incoming mobile repair and device sourcing requests.

### Real-Time Sync
- Powered by **Cloud Firestore** (`the-mobile-chapter-app`, database: `tmc-db`, region: `asia-south1`).
- Instant state updates across web and mobile devices without manual refreshes.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Frontend / Framework** | Flutter & Dart (71.6% Dart, cross-platform Web / Mobile / Desktop) |
| **Authentication** | Firebase Authentication |
| **Database** | Cloud Firestore (`tmc-db`, region `asia-south1`) |
| **Configuration & Rules** | Firebase CLI (`firebase.json`, `firestore.rules`, `firestore.indexes.json`) |

---

## Project Structure

```text
the-mobile-chapter-app/
├── flutter_application_1/   # Flutter application source & platform runners
├── main.dart                # Application entry point
├── pubspec.yaml             # Package metadata (the_mobile_chapter) & dependencies
├── pubspec.lock             # Locked dependency versions
├── analysis_options.yaml    # Dart linter configuration
├── .firebaserc              # Firebase project alias configuration
├── firebase.json            # Firebase hosting/services configuration
├── firestore.rules          # Cloud Firestore security rules
├── firestore.indexes.json   # Composite indexes for Firestore queries
└── README.md                # Project documentation
