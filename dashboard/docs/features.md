# Labees Dashboard — Feature Descriptions

> Derived from the Figma design (Dashboards frame).
> After a successful login the user is routed to one of two scenarios based on their role.

---

## Authentication (Shared Entry Flow)

These screens are shared between the admin and vendor portals.

| Screen | Description |
|--------|-------------|
| **Login** | Email/password login form for both admins and vendors. Leads to the role-appropriate dashboard on success. |
| **Create Account** | Vendor self-registration form. Collects store and personal details. |
| **Reset Password** | Initiates the password-recovery flow via email. |
| **New Password** | Lets the user set a new password after receiving a reset link. |
| **Verification (OTP)** | One-time passcode screen used during account creation and password reset to confirm identity. |

---

## Admin Scenario

Accessible to platform administrators only. The sidebar navigation is present on all screens.

### 1. Dashboard

Platform-wide performance overview, refreshable at any time.

**KPI cards**
- Total Active Vendors
- Total Orders
- Gross Revenue (QAR)

**Charts & analytics**
- Platform Growth chart — Revenue Growth vs User Acquisition (line chart, Jan–Oct, YTD filter, legend)
- Sales Performance tile — current value with a week-over-week growth indicator
- Gross Revenue tile — current value with a month-over-month growth indicator
- "Last updated" timestamp with a manual refresh button

---

### 2. Users Management

Centralised management of every user account on the platform.

**Summary KPI cards**
- Total Users
- Total Vendors
- Total Customers
- Suspended Users

**User table**

| Column | Notes |
|--------|-------|
| Name | Display name with avatar |
| User Type | `Admin` / `Vendor` / `Customer` badge |
| Email / Phone | Both shown |
| Join Date | Registration date |
| Total Activity / Spend | Revenue (for vendors) or spend (for customers) |
| Status | `Active` / `Pending` / `Inactive` badge |

**Actions**
- Search by name or email
- Add New User button (opens role-specific creation form)
- Paginated results (shows total count)

---

### 3. Vendor Details

Full profile and performance view for a single vendor. Reached from the Users Management table.

**Header row**
- Vendor avatar, name, status badge, managing admin, and join date
- Action buttons: **Edit Vendor**, **Suspend**, **Delete**

**KPI cards**
- Total Sales (QAR, with month-over-month trend)
- Total Orders (with trend indicator)
- Total Products (with "new items this week" note)
- Average Rating (out of 5, based on review count)

**Vendor Information panel**
- Full Name, Email Address, Phone Number, Store Name, Address

**Banking & Payment panel**
- Bank Name, IBAN / Account Number (masked), Payout Status (`Verified`)

**Vendor Performance chart**
- Monthly revenue bar chart (Jan–Dec) with a period filter (Last 30 Days default)

**Vendor Products table**
- Columns: Product Name (with thumbnail), Price (QAR), Stock, Status, Sales
- Row actions: View / Edit / Delete
- Search field and pagination

**Danger Zone**
- Remove Account — permanently deletes the vendor and all associated data (with confirmation warning)

---

### 4. Customer Details

Detailed view for a single customer account. Reached from the Users Management table.

**Order history table**

| Column | Notes |
|--------|-------|
| Order # | Unique identifier |
| Vendor | Fulfilling vendor |
| Status | Order lifecycle status |
| Total Amount | Order value |
| Actions | View / manage the order |

---

### 5. Add / Edit Users

Three separate creation forms, all accessible from the Users Management screen via "Add New User":

| Form | Purpose |
|------|---------|
| **Add New User: Admin** | Creates a new administrator account |
| **Add New User: Vendor** | Creates a new vendor account; includes store and banking fields |
| **Add New User: Customer** | Creates a new customer account |

An **Edit Seller Profile** screen is also available from Vendor Details to update an existing vendor's information.

---

### 6. Orders Management

Platform-wide list and management of all orders across vendors.

**Order table columns**
- Order #, Customer, Vendor, Items, Total Amount
- Payment Information (method and status)
- Status badge (`Processing`, `Shipped`, `Delivered`, `Returned`, etc.)
- Returns count

**Actions**
- Filter and search orders
- View order detail (payment info, payment method, payment status, confirmation)
- Initiate or review a return

---

### 7. Returns Management

Two screens handle the full return lifecycle.

#### Process Returns
- List of open return requests with key info
- Per-request: Update Status dropdown (`Pending Review`, `Approved`, `Rejected`)
- Admin Notes (internal) text field
- Print Slip action

#### Return Overview
- Individual return detail: Return Request # (e.g. `#RET-1042`)
- Requester info, ordered items, return reason
- Refund amount and original payment method
- Refund credit note: "Approving will credit X QAR within 3–5 business days"
- Review Actions panel: status selector + internal notes

---

### 8. System Settings

Platform-wide configuration. Accessible from the sidebar.

**System health KPIs**
- Active Modules count
- Server Health percentage (uptime)
- Total API Calls

**General Settings**
- Platform Name
- Contact Email

**Payment Methods** (each togglable on/off)
- Credit Card
- PayPal
- Cash on Delivery

**Notifications** (each togglable on/off)
- Email notifications
- SMS notifications
- Push notifications (mobile)

**Save Changes** button + last-updated timestamp

---

## Vendor Scenario

Accessible to registered vendors only. Includes a full onboarding flow before reaching the main dashboard.

### 1. Onboarding (Intro)

A welcome / splash screen shown to new vendors before account setup. Introduces the platform and leads to Create Account or Login.

---

### 2. Dashboard

Vendor-specific performance overview.

**KPI cards & stats**
- Total Sales, total orders, product count, average rating (mirrors the data shown to admins in Vendor Details)

**Charts**
- Revenue trend (monthly bar chart)

---

### 3. Manage Products

Full product catalogue management for the vendor.

**Product table**

| Column | Notes |
|--------|-------|
| Product Name | With thumbnail |
| Price (QAR) | |
| Stock | Quantity on hand |
| Status | `Active` / `Low Stock` / `Out of Stock` badge |
| Sales | Units sold |
| Actions | View / Edit / Delete |

**Features**
- Search products by name
- Add New Product button
- Pagination (shows total count, e.g. "Showing 1–3 of 450 results")

---

### 4. Add New Product

Form for creating a new product listing.

**Fields**
- Product Name
- Category (dropdown)
- Price (QAR)
- Stock quantity
- Product images (upload)
- Description
- Status (Active / Draft)

---

### 5. Product Reviews

Two review screens give vendors visibility into customer feedback.

#### Products Reviews
- List of reviews with star rating, reviewer name, comment, and date
- Summary rating header

#### Products Reviews 2
- Alternative or filtered view of reviews (e.g. by product)

---

### 6. Orders

Vendor-specific order management screen.

**Order table**
- Order #, Customer, Items, Total Amount, Status
- Filter and search

**Actions per order**
- View order details
- Reject Order (modal confirmation)

---

### 7. Process Returns

Vendor-side return request handling.

- List of return requests for the vendor's orders
- View return reason and requested refund
- Accept or reject the return request

---

### 8. Store Profile

Read-only view of the vendor's public store page.

**Sections**
- Store banner / branding
- Store stats (sales, orders, rating, products)
- Full product catalogue with filters

---

### 9. Edit Store Profile

Editable form for updating the store's public-facing information (store name, description, logo, banner, address).

---

### 10. Edit Seller Profile

Editable form for the vendor's personal/business profile (name, email, phone).

---

### 11. Payment Information

Banking and payout details for the vendor account.

**Fields**
- Bank Name
- IBAN / Account Number
- Payment Method
- Payment Status
