# FieldTrack — Web Guide 

This guide explains how FieldTrack works on the **website only**. It is written for managers, company admins, and platform operators — not for programmers.

---

## What is FieldTrack?

FieldTrack helps companies **manage field workers** — sales reps, merchandisers, delivery staff, or anyone who works outside the office.

The website lets you:

- See where your team is working **right now**
- Know who has **checked in** and who has not started their day
- Get **warnings** when someone leaves their assigned area
- Review **attendance history** and download reports
- Set up **employees**, **work zones (territories)**, and **NFC cards** for check-in

Field workers use a **tap link** (opened from their NFC card) to check in and out. While they are checked in, the system records their location during their **working hours**.

---

## Two different areas on the website

FieldTrack has **two separate sign-in areas**. They are not the same thing.

| Area | Who signs in here | What it is for |
|------|-------------------|----------------|
| **Company Dashboard** (`/login`) | Your company’s managers and admins | Run day-to-day field operations for **your team only** |
| **Platform Admin** (`/admin/login`) | FieldTrack platform operator only | Create **new company accounts** and see a high-level view across all companies |

If you work for a sales company using FieldTrack, you almost always use the **Company Dashboard**, not Platform Admin.

---

## User roles inside a company

When someone from your company signs in, they have one of these roles:

| Role | What they can do on the website |
|------|----------------------------------|
| **Admin** | Everything: live maps, reports, alerts, **and** team setup (employees, territories, NFC cards) |
| **Manager** | View and use all **Operations** pages (maps, alerts, attendance). Cannot change team setup. |
| **Viewer** | Same viewing access as a manager for operations pages. Cannot change team setup. |

Only **Admins** see the **Team setup** section in the sidebar (Employees, Territories, NFC Cards).

---

## How tracking works (simple explanation)

Think of the day in four steps:

### 1. Setup (done once by your company admin)

1. **Add employees** — name, employee number, phone, territory, and **working hours** (e.g. 9:00 AM to 5:00 PM).
2. **Draw territories** — map areas where each person is allowed to work.
3. **Add visit points** (optional) — specific stops inside a territory, like “Store A” or “Warehouse B”.
4. **Issue NFC cards** — each employee gets a unique tap link tied to their profile.

### 2. Start of shift — check-in

The field worker **taps their NFC card** (or opens their personal tap link in a browser with location turned on).

- The system checks their **GPS location**.
- If they are **inside their territory**, check-in is **approved**.
- If they are **outside** their territory, check-in is **rejected** and managers may get an alert.

After a successful check-in, **location tracking starts**.

### 3. During the shift — automatic location updates

While checked in, the system sends **location updates about once per minute** (as long as the browser or device allows location access).

Important rules:

- Tracking only runs **while the employee is checked in**.
- Tracking only happens **during that employee’s working hours** (the times set when they were created or edited).
- When working hours end, tracking **stops automatically** and the system tries to **check them out**.

If someone moves **outside their territory** while checked in, managers receive an **alert**.

### 4. End of shift — check-out

The worker taps again to **check out**. Check-out can work from anywhere (they do not need to be inside the territory to leave).

After check-out, **no more location updates** are recorded until the next check-in.

---

## The field worker tap page (web)

**Address:** opens from each employee’s personal tap link (example: `yoursite.com/tap?t=...`)

This page is **not** the manager dashboard. It is what the **field worker** sees when they tap their card.

On this page they can:

- **Check in** to start their shift (must be inside their territory)
- **Check out** to end their shift
- See **visit points** in their territory and confirm when they arrive at each stop
- See a short message confirming whether attendance was approved or rejected

Managers do not use this page for monitoring — they use the **dashboard** instead.

---

## Company Dashboard — page by page

After signing in at **Company sign in**, managers and admins land in the **Dashboard**. The menu on the left has two groups: **Operations** and **Team setup** (admins only).

---

### Home — Overview (`/dashboard`)

**Purpose:** Your morning snapshot of the field team.

**What you see:**

- **Checked in** — how many people are currently on shift
- **Outside territory** — how many are checked in but outside their assigned zone
- **Not started** — active employees who have not checked in today
- **Active team** — total active employees

**What you can do:**

- Click any number or quick link to jump to Live Map, Heat Map, Alerts, or Attendance
- See a banner if there are **open alerts** that need attention

This page refreshes when you load it; the numbers reflect the current moment.

---

### Live Map (`/dashboard/map`)

**Purpose:** See where your team is **right now** on a map.

**What you see:**

- A pin for each employee who is checked in (or their last known position)
- **Territory boundaries** drawn on the map
- Color or status showing if someone is inside or outside their zone

**What you can do:**

- Watch the map update automatically (about every 30 seconds)
- Understand who is working where without calling each person

Best for: supervisors who want a real-time picture of the field.

---

### Heat Map (`/dashboard/heatmap`)

**Purpose:** See **where people have been** over time, not just where they are now.

**What you see:**

- A map showing the **trail of GPS points** from the last 24 hours
- Density of movement — useful to see which routes or areas got the most visits

**What you can do:**

- **Filter by employee** to focus on one person’s movements
- Review patterns over the day (did they cover the area they were assigned?)

Best for: end-of-day review or investigating route coverage.

---

### Alerts (`/dashboard/alerts`)

**Purpose:** A list of **problems or warnings** the system detected automatically.

**Typical alert types:**

- Employee **outside their territory**
- **Duplicate check-in** attempt (already checked in)
- **GPS quality** concerns (weak signal or suspicious movement)

**What you can do:**

- View **Open**, **Acknowledged**, or **All** alerts
- Read who triggered the alert, when, and what happened
- Open a map link when location is available
- **Acknowledge** an alert after you have handled it (so your team knows it was seen)

The list refreshes automatically about every 30 seconds.

---

### Attendance (`/dashboard/attendance`)

**Purpose:** A searchable **history** of every check-in, check-out, and attendance attempt.

**What you see:**

- Date and time of each event
- Employee name and number
- Type (check-in or check-out)
- Status (approved or rejected)
- Territory name
- Location coordinates
- Reason if rejected

**What you can do:**

- Filter by **date range**, **employee**, **status**, and **type**
- Move through pages of results
- **Export to CSV or Excel** for payroll, HR, or audits

Best for: monthly reporting and proving who was on shift and when.

---

### Employees (`/dashboard/employees`) — Admins only

**Purpose:** Manage your **field team roster**.

**What you can do:**

**Add a new employee**

- Full name
- Employee number (your internal ID, e.g. EMP-001)
- Phone (optional)
- Territory assignment
- **Work start** and **work end** times (when GPS tracking is allowed)

**Manage existing employees**

- Assign or change **territory**
- Edit **working hours** directly in the team table
- **Activate** or **deactivate** an employee
- **Delete** an employee (removes their history and NFC links)
- Open **Daily** or **Monthly** attendance report cards for one person

Working hours matter: if an employee’s shift ends at 5:00 PM, location tracking stops at that time even if they forget to check out.

---

### Territories (`/dashboard/territories`) — Admins only

**Purpose:** Define **geographic work zones** on a map.

**What you can do:**

- **Draw a polygon** on the map to outline an area (e.g. “Riyadh Zone A”)
- **Save** and name each territory
- Open **visit points** for a territory

**Visit points** (optional stops inside a territory):

- Place named points on the map (e.g. “Store on Olaya Street”)
- Set how close a worker must be to confirm a visit
- Workers see these on their tap page and can confirm each stop

Territories are used to approve check-ins and to trigger alerts when someone leaves the zone.

---

### NFC Cards (`/dashboard/nfc`) — Admins only

**Purpose:** Create and manage the **tap links** employees use to check in.

**What you can do:**

- **Issue a new card** for an employee — the system creates a unique tap URL
- **Copy the tap URL** to program an NFC card or send to the worker
- See all issued cards, when they were last used, and whether they are active
- **Deactivate** a lost or replaced card so it can no longer be used

Each employee should have an active tap link before they go to the field.

---

## Platform Admin Panel — page by page

This area is for the **FieldTrack platform operator** — the person or team that sells or hosts FieldTrack for multiple companies. Sign in at **Platform admin** (`/admin/login`).

Platform admins **do not** run daily field operations here. Companies do that in their own dashboard.

---

### Platform Overview (`/admin`)

**Purpose:** High-level summary of the whole platform.

**What you see:**

- Total number of companies, employees, visit points, and NFC links
- How many employees are checked in **right now** across all companies
- Quick links to every platform report
- A short list of recently active companies

---

### Companies (`/admin/companies`)

**Purpose:** Create and inspect **customer companies**.

**What you can do:**

- **Create a new company** — company name, plus the first admin person’s name, email, and password
- After creation, that admin signs in at the normal **Company sign in** page
- Expand any company to see their employees, visit points, and NFC links (read-only overview)

This is how a new customer gets access to FieldTrack.

---

### Live Activity (`/admin/activity`)

**Purpose:** See who is checked in **across all companies** at this moment.

**What you see:**

- Total employees on shift platform-wide
- Per-company breakdown of checked-in staff

Useful for platform support and monitoring overall usage.

---

### All Employees (`/admin/employees`)

**Purpose:** A **cross-company list** of every field worker on the platform.

**What you see:**

- Employee name, number, company, territory, and active status

This is an overview — editing employees is done inside each company’s own dashboard.

---

### Visit Points (`/admin/visit-points`)

**Purpose:** See every **visit point** created by all companies.

**What you see:**

- Point name, territory, company, and map coordinates

Again, this is for platform oversight — companies manage their own visit points under Territories.

---

### NFC Links (`/admin/nfc`)

**Purpose:** See every **tap URL** issued across all companies.

**What you see:**

- Which employee and company each link belongs to
- Whether the link is active and when it was last used

---

## Public pages (no sign-in required)

### Home page (`/`)

The landing page explains FieldTrack briefly and offers two choices:

- **Company sign in** — for your company’s dashboard
- **Platform admin** — for the platform operator only

### Company sign in (`/login`)

Where managers and company admins enter their email and password to open the dashboard.

### Platform sign in (`/admin/login`)

Where the platform operator signs in to manage companies.

---

## Typical workflow for a new company

1. **Platform operator** creates the company account in Platform Admin → Companies.
2. **Company admin** signs in at Company sign in.
3. Admin goes to **Territories** and draws work zones.
4. Admin goes to **Employees** and adds each field worker with working hours.
5. Admin goes to **NFC Cards** and issues a tap link for each employee.
6. Field workers tap to check in each morning.
7. **Managers** use **Overview**, **Live Map**, and **Alerts** during the day.
8. At end of day, workers check out (or tracking stops when working hours end).
9. **HR or payroll** uses **Attendance** to export reports.

---

## Quick reference — who does what?

| Task | Who | Where on the website |
|------|-----|----------------------|
| Create a new customer company | Platform operator | Platform Admin → Companies |
| Add employees and working hours | Company admin | Dashboard → Employees |
| Draw territories and visit points | Company admin | Dashboard → Territories |
| Issue NFC tap links | Company admin | Dashboard → NFC Cards |
| Watch team live on a map | Manager or admin | Dashboard → Live Map |
| Review movement history | Manager or admin | Dashboard → Heat Map |
| Handle warnings | Manager or admin | Dashboard → Alerts |
| Export attendance | Manager or admin | Dashboard → Attendance |
| Check in / out | Field worker | Tap page (from NFC card) |

---

## Tips for managers

- **Check Overview first** each morning to see who has not started.
- **Open Alerts regularly** — unacknowledged alerts mean something may need a phone call.
- **Set realistic working hours** per employee so tracking stops when the shift should end.
- **Assign a territory** before expecting check-ins to work — without a territory, check-in will fail.
- **Deactivate NFC cards** when an employee leaves the company.

---

*This guide describes the FieldTrack web application. It does not cover the separate mobile app.*
