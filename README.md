# The Mobile Chapter

Flutter e-commerce & service app for **The Mobile Chapter** — *Second-hand phones. First-class quality.*

- **Website:** https://themobilechapter.com/
- **Instagram:** https://www.instagram.com/the_mobile_chapter/
- **Contact:** `+91 80079 31662`

## Features
- **Dual Login Portal:** Separate **Customer** (`Sign in / Create Account`) and **Business Admin** portals backed by **Firebase Auth**.
- **Real-Time Multi-Device Sync:** Powered by **Cloud Firestore** (`the-mobile-chapter-app` / database `tmc-db` in `asia-south1`).
- **Customer Storefront:** Pre-owned, refurbished & brand-new devices, laptops, audio, wearables & accessories with 4-point inspection checklists, battery health/grade/warranty badges, live search & filters, wishlist sync, cart with coupons (`CHAPTER10` / `SAVE10`), multi-method payment gateway checkout (UPI, Card, Net Banking, No-Cost EMI, COD — sandbox mode), live order tracking, and mobile repair / device sourcing requests.
- **Business Admin Portal:** Live revenue & KPI dashboard, inventory breakdown, full product CRUD showcase, order status updates, and repair/sourcing request management.

## Getting Started
```bash
flutter pub get
flutter run -d chrome
```

To promote an account to Business Admin, sign up normally via the Customer tab, then set `role: "admin"` on `users/<uid>` in the Firestore `tmc-db` console.

## Notes
- Folder path: `The Mobile Chapter` (Dart package name in `pubspec.yaml` stays `the_mobile_chapter` because Dart package names must be lowercase with underscores).
- Before accepting live payments, connect a server-side payment gateway verification flow (e.g., Razorpay / Stripe with Cloud Functions).
