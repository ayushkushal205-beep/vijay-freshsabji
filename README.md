# Vijay Fresh Sabji — Firebase Admin Panel

Features:
- Dashboard: product count, orders, pending orders, revenue
- Product Add
- Product Edit
- Product Delete
- Stock quantity management
- Product category, price and unit
- Optional image URL
- Live Firestore product list
- Live Firestore order list
- Order status: Pending, Confirmed, Out for Delivery, Delivered, Cancelled
- Admin-only Firestore writes using a Firebase custom claim

## Firebase setup
Run:
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure

This generates `lib/firebase_options.dart`.

## Admin security
The Firestore rules use a custom claim:
`admin == true`

A user's token must have the admin claim before they can add/edit/delete products or change order status.

Do NOT make all users admins. Set the claim securely using Firebase Admin SDK / a trusted backend.

## Expected product document
products/{id}:
name: "टमाटर"
price: 25
stock: 120
unit: "/kg"
category: "सब्ज़ियाँ"
imageUrl: ""
active: true
createdAt: server timestamp

## Expected order document
orders/{id}:
userId: "firebase-user-id"
customerName: "Customer"
total: 523
status: "Pending"
createdAt: server timestamp

The app is a working UI/service starter; your Firebase project configuration and admin claim must be supplied/configured in your own Firebase project.
