# Facility Flow Master Test Catalog

## 1. API Testing (Karate BDD)
The following scenarios are covered in `testing/booking.feature`:

| Feature | Scenario | Description |
|---------|----------|-------------|
| **Booking Creation** | Create booking successfully | Validates basic booking submission. |
| **Booking Creation** | Fail if slot already booked | Negative test for duplicate slot detection. |
| **Slot Conflict** | Prevent double booking | Ensures conflict resolution logic works correctly. |
| **Get Bookings** | Fetch all bookings | Validates the GET endpoint for retrieving all bookings. |
| **HOD Approval** | Approve booking by HOD | Tests the HOD approval workflow and signature. |
| **Hall Approval** | Approve booking by hall manager | Tests the final approval step by the Hall Manager. |
| **Hall Rejection** | Reject booking with reason | Validates rejection logic and reason storage. |
| **Full Workflow** | Complete booking lifecycle | Tests the end-to-end flow from creation to final approval. |
| **Edge Cases** | Invalid booking ID | Ensures the system handles non-existent IDs gracefully (404). |

## 2. Automated UI Testing (Selenium)
- `testing/selenium_test.py`: Covers login, registration, and basic navigation.

## 3. Performance Testing
- `testing/performance_test.py`: Validates API response times under load.
