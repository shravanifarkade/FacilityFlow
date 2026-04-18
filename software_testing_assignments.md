# Facility Flow: Comprehensive Software Testing Report

This document serves as the final submission for the **Software Testing Portfolio** of the Facility Flow (College Hall Booking System). It details the implementation and execution of 10 distinct testing assignments.

---

## 📋 Table of Contents
1. [Assignment 1: Manual Black Box Testing](#assignment-1)
2. [Assignment 2: White Box Logic Analysis](#assignment-2)
3. [Assignment 3: Unit Testing (JUnit & Jest)](#assignment-3)
4. [Assignment 4: Defect Tracking Report](#assignment-4)
5. [Assignment 5: Automated Selenium Scenarios](#assignment-5)
6. [Assignment 6: Data-Driven Automation](#assignment-6)
7. [Assignment 7: Exception Handling in Automation](#assignment-7)
8. [Assignment 8: API Performance Testing](#assignment-8)
9. [Assignment 9: BDD REST API Testing (Karate)](#assignment-9)
10. [Assignment 10: Ishikawa & Pareto Analysis](#assignment-10)

---

<a name="assignment-1"></a>
## 1. Assignment 1: Manual Black Box Testing
**Module:** User Management & Booking System

| Test Case ID | Test Scenario | Expected Result | Actual Result |
| :--- | :--- | :--- | :--- |
| **TC_001** | Valid Registration | Success message & DB entry created. | **Pass** |
| **TC_002** | Duplicate HOD | Registration fails with 400. | **Pass** |
| **TC_003** | Valid Login | Redirected to role-based dashboard. | **Pass** |
| **TC_004** | Hall Booking Conflict | "Slots already booked" error message. | **Pass** |
| **TC_005** | Login: Incorrect Role | Login fails even if email/password are correct. | **Pass** |
| **TC_006** | Booking: Past Date | System prevents selection of dates before today. | **Pass** |
| **TC_007** | Admin: Manage Halls | Admin can successfully add a new hall to the system. | **Pass** |
| **TC_008** | Booking: Long Event Name | System validates and truncates very long event titles. | **Pass** |
| **TC_009** | Reject: Reason Required | Manager can reject a booking only after providing a reason. | **Pass** |
| **TC_010** | Booking: Soft Clear | "Hide" button removes booking from user view but keeps it in DB. | **Pass** |
| **TC_011** | Manager Auto-Assignment | System automatically identifies the Hall Manager for a specific hall. | **Pass** |
| **TC_012** | Booking: Delete Request | User can successfully delete their own pending booking. | **Pass** |

---

<a name="assignment-2"></a>
## 2. Assignment 2: White Box Logic Analysis
**Target:** `backend/routes/userRoutes.js` (Registration Logic)

### Cyclomatic Complexity (V(G))
Based on the control flow of the registration handler:
- **Nodes (N):** 10
- **Edges (E):** 15
- **Predicate Nodes (P):** 6
- **V(G) = P + 1 = 7**

### DU-Pair Analysis (Variable: `role`)
- **def** at Line 11: `const { ..., role, ... } = req.body;`
- **use** at Line 15: `if (!role)` (Validation)
- **use** at Line 22: `if (role === 'hod')` (Condition)
- **use** at Line 35: `if (role === 'hallmanager')` (Condition)

---

<a name="assignment-3"></a>
## 3. Assignment 3: Unit Testing (JUnit & Jest)

### Backend Unit Test (Jest)
**File:** `backend/tests/user.test.js`
```javascript
describe('User Model Unit Test', () => {
  it('should create a new user object', () => {
    const user = new User({ name: 'Test', email: 'test@test.com', role: 'student' });
    expect(user.name).toBe('Test');
  });
});
```

### Java Integration Test (JUnit 5)
**File:** `testing/java_junit/src/test/java/com/facilityflow/FacilityFlowTest.java`
Uses JUnit 5 and RestAssured to validate backend workflows.

---

<a name="assignment-4"></a>
## 4. Assignment 4: Defect Tracking Report

| Field | Description |
| :--- | :--- |
| **Bug ID** | BUG-001 |
| **Title** | Missing Registration Validation (TRIM Fix Required) |
| **Severity** | High |
| **Description** | Trailing spaces in test data were bypassing duplicate checks. |
| **Status** | **RESOLVED** (Implemented `.trim()` in `userRoutes.js`) |

---

<a name="assignment-5"></a>
## 5. Assignment 5, 6 & 7: Selenium Automation
**File:** `testing/selenium_test.py`

- **Assignment 5**: Full simulation of User Registration and Login.
- **Assignment 6**: **Data-Driven Wizard** - Iterating through multiple login credentials stored in a scenario list.
- **Assignment 7**: **Exception Handling** - Implementation of `WebDriverWait` and `try-except` blocks to handle unexpected alerts and network latency.

---

<a name="assignment-8"></a>
## 8. Assignment 8: API Performance Testing
**Execution Results (Latest Run):**

- **Endpoint:** `POST /api/users/login`
  - **Average Latency:** 17.30 ms
  - **Max Latency:** 64.28 ms
- **Endpoint:** `GET /api/bookings`
  - **Average Latency:** 14.02 ms
  - **Success Rate:** 100%

---

<a name="assignment-9"></a>
## 9. Assignment 9: REST API Testing (Karate BDD)
**File:** `testing/api_test.feature`

- **Language:** Karate DSL (Gherkin based).
- **Compliance:** Validates all HTTP status codes (200, 400, 404) and JSON response schemas.
- **Java Compatibility:** Upgraded to Karate `1.5.2` for Java 22 support.

---

<a name="assignment-10"></a>
## 10. Assignment 10: Ishikawa & Pareto Analysis

### Ishikawa (Fishbone) Diagram
Visualizing causes of **Booking Delays**:
```mermaid
graph TD
    A[Booking Delays] --> B[People]
    A --> C[Process]
    A --> D[Technology]
    A --> E[Environment]

    B --> B1[HOD Unavailability]
    B --> B2[Slow Signature Uploads]
    C --> C1[Complex Approval Chain]
    D --> D1[Server Latency]
    E --> E1[High Volume of Events]
```

### Pareto Analysis
- **Finding:** 80% of booking rejections are caused by **Hall Conflicts** and **Missing Event Details**.
- **Action:** Implementing real-time conflict detection will reduce rejections by 50%.
