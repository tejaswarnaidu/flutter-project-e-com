# 🛒 Multi-Role E-Commerce Application  

Customer | Agent (Delivery Partner) | Admin | Super Admin  

---

## 🚀 Introduction  
This system connects customers, agents (delivery/service partners), admins, and a super admin under one platform. It provides:  
- Smooth customer experience to browse and order products  
- Real-time delivery management for agents  
- Analytics dashboard for admins  
- Full system control for super admins  

---

## 📱 Applications Overview  

### **Customer App**  
- Registration & Login  
- Profile Management  
- Product Browsing (categories, subcategories, search)  
- Cart & Checkout (Razorpay + COD)  
- Real-time Order Tracking  
- Push Notifications  
- Reviews & Ratings  
- Invoice & Shipping details  

👉 Repo: [Customer App](https://github.com/tejaswarnaidu/customer)  

---

### **Agent App (Delivery/Service Partner)**  
- Agent Verification by Super Admin  
- Accept/Reject Orders  
- Update Order Status (Accepted → Picked → Delivered)  
- Wallet System (₹5 per delivery, auto-updated)  
- Profile Management  
- Push Notifications  

👉 Repo: [Agent App](https://github.com/tejaswarnaidu/flutter-project-e-com)  

---

### **Admin Panel**  
- Login to Dashboard  
- Reports & Analytics (Orders, Agent Performance, Revenue)  
- Export Reports (PDF/Excel)  
- Read-only access (no user/system modifications)  

👉 Repo: [Admin Panel](https://github.com/tejaswarnaidu/ecom-admin)  

---

### **Super Admin Panel**  
- Manage Customers, Agents, and Admins  
- Agent Verification & Role Management  
- Full Order Management  
- Wallet & Payment Control (Razorpay, Payouts)  
- Advanced Reports & Analytics  
- Configure Notifications (Firebase FCM)  
- Security & Compliance Management  

---

## 🔔 Notification Flow  
- **Customer App:** order confirmations, updates  
- **Agent App:** new orders, wallet updates  
- **Admin:** report alerts  
- **Super Admin:** system alerts, fraud detection  

---

## 💳 Payment & Wallet Flow  
- **Customer → Payment:** Razorpay / COD  
- **Agent → Wallet:** ₹5 commission/order  
- **Super Admin → Control:** full payouts & transactions  

---

## 📦 Shipping & Invoice Flow  
- Customer: invoice & shipping details instantly  
- Agent: delivery address + instructions  
- Admin: access reports  
- Super Admin: full invoice/shipping control  

---

## 🗄️ Tech Stack  
- **Frontend:** Flutter (Android/iOS apps)  
- **Backend:** Firebase, MongoDB  
- **Payments:** Razorpay  
- **Cloud Storage:** Firebase  
- **Notifications:** Firebase Cloud Messaging (FCM)  

---

## 🎥 Demo  
- Add screenshots in `/assets/screenshots/`  
- Add demo video (YouTube/GDrive) link here  

[![Demo Video](https://img.shields.io/badge/Watch-Demo-red)](https://youtu.be/your-demo-video-link)
