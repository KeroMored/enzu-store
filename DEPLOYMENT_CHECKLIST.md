# Production Deployment Checklist ✅

**Estimated Time:** 35 minutes  
**Prerequisites:** Firebase CLI installed, Firebase project created

---

## Phase 1: Firebase Configuration (10 minutes)

### 1.1 Deploy Security Rules

```bash
# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Storage rules
firebase deploy --only storage
```

**Verify:**
- [ ] Go to Firebase Console → Firestore → Rules
- [ ] Check "Last Published" timestamp is recent
- [ ] Review rules content matches `firestore.rules` file

---

### 1.2 Create Admin User

**Step 1: Firebase Authentication**
- [ ] Go to Firebase Console → Authentication → Users
- [ ] Click "Add User"
- [ ] Email: `KrullusMoreed@gmail.com`
- [ ] Password: [Generate strong password - save in password manager]
- [ ] Copy the User UID (e.g., `abc123xyz...`)

**Step 2: Firestore Admin Document**
- [ ] Go to Firebase Console → Firestore → Data
- [ ] Click "Start Collection"
- [ ] Collection ID: `admins`
- [ ] Document ID: [Paste User UID from step 1]
- [ ] Add fields:

| Field | Type | Value |
|-------|------|-------|
| userId | string | [User UID] |
| email | string | KrullusMoreed@gmail.com |
| displayName | string | Admin User |
| role | string | superAdmin |
| isActive | boolean | true |
| createdAt | timestamp | [Click "Set to current time"] |
| createdBy | string | system |

- [ ] Click "Save"

---

### 1.3 Firebase Configuration in Code

- [ ] Open `web/index.html`
- [ ] Find the Firebase config section
- [ ] Replace with your project's config:

```html
<script>
  const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "ecomerce.firebaseapp.com",
    projectId: "ecomerce",
    storageBucket: "ecomerce.appspot.com",
    messagingSenderId: "123456789",
    appId: "1:123456789:web:abcdef"
  };
  firebase.initializeApp(firebaseConfig);
</script>
```

**Get your config:**
- Firebase Console → Project Settings → General → Your apps → Web app
- Copy the config object

---

## Phase 2: Build & Deploy (10 minutes)

### 2.1 Build Production Bundle

```bash
# Build optimized web app
flutter build web --release
```

**Expected Output:**
```
✓ Built build/web
```

- [ ] Check `build/web` folder exists
- [ ] Check `build/web/index.html` exists

---

### 2.2 Deploy to Firebase Hosting

```bash
# First time: Initialize Firebase Hosting
firebase init hosting
# Select: build/web as public directory
# Configure as single-page app: Yes
# Set up automatic builds: No (for now)

# Deploy
firebase deploy --only hosting
```

**Expected Output:**
```
✓ Deploy complete!
Project Console: https://console.firebase.google.com/project/your-project
Hosting URL: https://your-project.web.app
```

- [ ] Note your Hosting URL
- [ ] Open URL in browser
- [ ] Verify homepage loads

---

## Phase 3: Testing (10 minutes)

### 3.1 Public Storefront Tests

- [ ] Visit: `https://your-project.web.app`
- [ ] Browse product catalog
- [ ] Search for products
- [ ] Filter by category
- [ ] Add item to cart
- [ ] View cart (should persist on refresh)
- [ ] Proceed to checkout
- [ ] Fill Egyptian address form
- [ ] Complete order (test mode)
- [ ] Note tracking token from confirmation page

---

### 3.2 Order Lookup Test

- [ ] Go to: `https://your-project.web.app/orders/track` (if implemented)
- [ ] Or use tracking token + phone from previous test
- [ ] Verify order details display

---

### 3.3 Admin Dashboard Tests

- [ ] Go to: `https://your-project.web.app/admin/login`
- [ ] Email: `KrullusMoreed@gmail.com`
- [ ] Password: [Your admin password]
- [ ] Click "Login"

**Verify:**
- [ ] Redirects to admin dashboard
- [ ] Dashboard shows statistics
- [ ] Sidebar navigation works
- [ ] Can view orders list
- [ ] Can view financial reports

---

### 3.4 Security Tests

**Test 1: Public Access Restrictions**
- [ ] Open browser incognito mode
- [ ] Try to access: `https://your-project.web.app/admin`
- [ ] Should redirect to `/admin/login`

**Test 2: Cost Price Protection**
- [ ] Open browser console (F12)
- [ ] Go to Network tab
- [ ] Browse product catalog
- [ ] Check Firestore requests
- [ ] Verify `costPrice` field NOT in responses

**Test 3: Unauthorized Order Access**
- [ ] Try to guess order URLs
- [ ] Should get "Access Denied" or redirect

---

## Phase 4: Firestore Indexes (5 minutes)

Firestore will automatically suggest creating indexes when you use the admin dashboard. When you see an error message with an index link:

- [ ] Click the error message link (opens Firebase Console)
- [ ] Or manually create these indexes:

### Required Indexes:

**Index 1: Orders by Status**
- Collection: `orders`
- Fields indexed:
  - status: Ascending
  - createdAt: Descending
- Query scope: Collection

**Index 2: Orders by Customer**
- Collection: `orders`
- Fields indexed:
  - customerId: Ascending
  - createdAt: Descending
- Query scope: Collection

**Index 3: Orders by Tracking Token**
- Collection: `orders`
- Fields indexed:
  - trackingToken: Ascending
- Query scope: Collection

**Index 4: Products by Category**
- Collection: `products`
- Fields indexed:
  - category: Ascending
  - isActive: Ascending
  - createdAt: Descending
- Query scope: Collection

**Index 5: Expenses by Category**
- Collection: `expenses`
- Fields indexed:
  - category: Ascending
  - date: Descending
  - isVoided: Ascending
- Query scope: Collection

**How to Create:**
1. Firebase Console → Firestore → Indexes
2. Click "Create Index"
3. Fill in collection and fields
4. Click "Create"
5. Wait for index to build (usually <1 minute)

---

## Phase 5: Performance Audit (5 minutes)

### 5.1 Run Lighthouse

- [ ] Open your deployed site in Chrome
- [ ] Open DevTools (F12)
- [ ] Go to "Lighthouse" tab
- [ ] Select:
  - ✅ Performance
  - ✅ Accessibility
  - ✅ Best Practices
  - ✅ SEO
- [ ] Click "Analyze page load"

**Target Scores:**
- Performance: ≥80
- Accessibility: ≥90 (WCAG AA)
- Best Practices: ≥90
- SEO: ≥80

---

### 5.2 Review Performance Metrics

**Check these metrics:**
- [ ] First Contentful Paint (FCP): <1.8s
- [ ] Largest Contentful Paint (LCP): <2.5s
- [ ] Total Blocking Time (TBT): <200ms
- [ ] Cumulative Layout Shift (CLS): <0.1
- [ ] Speed Index: <3.4s

**If scores are low:**
- Optimize images (convert to WebP)
- Enable caching headers
- Implement code splitting
- Use CDN for static assets

---

## Phase 6: Monitoring Setup (Optional but Recommended)

### 6.1 Firebase Performance Monitoring

- [ ] Firebase Console → Performance
- [ ] Click "Get Started"
- [ ] Enable Performance Monitoring
- [ ] Add to your app (usually auto-configured)

---

### 6.2 Firebase Crashlytics

- [ ] Firebase Console → Crashlytics
- [ ] Click "Get Started"
- [ ] Enable Crashlytics
- [ ] Monitor crash reports

---

### 6.3 Budget Alerts

- [ ] Go to Google Cloud Console
- [ ] Navigation → Billing → Budgets & alerts
- [ ] Create budget:
  - Name: Firebase Monthly Budget
  - Amount: $50 (or your limit)
  - Alert at: 50%, 90%, 100%
- [ ] Add email notification

---

## Phase 7: Documentation & Handoff

### 7.1 Update Documentation

- [ ] Update README.md with production URL
- [ ] Document admin credentials securely
- [ ] Create incident response plan
- [ ] Document backup/restore procedures

---

### 7.2 Backup Strategy

**Automated Backups:**
- [ ] Firebase Console → Firestore → Backups
- [ ] Enable scheduled backups (if available in your plan)

**Manual Backup:**
- [ ] Export Firestore data:
```bash
gcloud firestore export gs://[BUCKET_NAME]/[EXPORT_FOLDER]
```

---

## Post-Deployment Checklist

### Week 1
- [ ] Monitor Firebase usage daily
- [ ] Check error logs (Crashlytics)
- [ ] Review Firestore read/write counts
- [ ] Check Storage bandwidth usage
- [ ] Collect user feedback

### Week 2
- [ ] Run performance audit again
- [ ] Analyze user behavior (Firebase Analytics)
- [ ] Optimize slow queries
- [ ] Add missing Firestore indexes

### Month 1
- [ ] Review security rules
- [ ] Update dependencies
- [ ] Implement feedback
- [ ] Plan next features

---

## Rollback Plan (In Case of Emergency)

### If deployment fails:

**Option 1: Rollback Hosting**
```bash
firebase hosting:rollback
```

**Option 2: Rollback Firestore Rules**
- [ ] Firebase Console → Firestore → Rules
- [ ] Click "View History"
- [ ] Select previous version
- [ ] Click "Publish"

**Option 3: Disable Admin Access**
- [ ] Firebase Console → Firestore → admins collection
- [ ] Set `isActive: false` for affected admin

---

## Success Criteria

### Deployment is successful when:
- [x] Security rules deployed
- [x] Admin user created and can login
- [x] Public storefront accessible
- [x] Checkout flow works end-to-end
- [x] Admin dashboard functional
- [x] No console errors
- [x] Lighthouse scores meet targets
- [x] Firebase costs within budget

---

## Support Contacts

**Firebase Issues:**
- Firebase Console: https://console.firebase.google.com
- Firebase Support: https://firebase.google.com/support

**Flutter Issues:**
- Flutter Docs: https://flutter.dev/docs
- Stack Overflow: [flutter] tag

**Project Admin:**
- Email: KrullusMoreed@gmail.com

---

## Final Sign-Off

**Deployed By:** ___________________  
**Date:** ___________________  
**Production URL:** ___________________  
**Admin URL:** ___________________  

**Verification:**
- [ ] All public features work
- [ ] Admin can login and access dashboard
- [ ] Security rules prevent unauthorized access
- [ ] Performance meets targets
- [ ] Monitoring enabled
- [ ] Documentation updated

**Status:** ✅ PRODUCTION DEPLOYMENT COMPLETE

---

**Next Steps:**
1. Monitor for 24 hours
2. Collect user feedback
3. Plan Phase 6-7 completion
4. Implement performance optimizations
