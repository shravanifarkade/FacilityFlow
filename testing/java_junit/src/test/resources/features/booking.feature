Feature: Booking Creation and Management

Background:
  * url 'http://localhost:5000/api'
  # Cleanup bookings before each scenario to avoid slot conflicts
  * path 'bookings/test/clear'
  * method delete

# 1. Booking Creation Feature
Scenario: Create booking successfully
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-04-20", timeSlots: ["10-11 AM"], submittedBy: "Shravani" }
  When method POST
  Then status 200
  And match response.message == 'Booking Submitted'

# ❗ Negative Case (REQUIRED)
Scenario: Fail if slot already booked
  # First, create a booking and approve it (since the backend checks for approved bookings)
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-04-20", timeSlots: ["10-11 AM"], submittedBy: "Shravani" }
  When method POST
  Then status 200
  * def bId = response.booking._id

  # Approve it so it counts as a conflict
  Given path 'bookings/approve/hod', bId
  And request { hodSignature: "sign.png" }
  When method PUT
  Then status 200

  # Now try to book the same slot
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-04-20", timeSlots: ["10-11 AM"] }
  When method POST
  Then status 400

# 🔹 2. Slot Conflict Test ⭐ (MOST IMPORTANT)
Scenario: Prevent double booking
  # Step 1: Create an initial booking
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-04-20", timeSlots: ["10-11 AM"], submittedBy: "Setup User" }
  When method POST
  Then status 200
  * def setupId = response.booking._id

  # Step 2: Approve it so the conflict logic triggers
  Given path 'bookings/approve/hod', setupId
  And request { hodSignature: "setup.png" }
  When method PUT
  Then status 200

  # Step 3: Try to book the same slot
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-04-20", timeSlots: ["10-11 AM"] }
  When method POST
  Then status 400
  And match response.message contains 'already booked'

# 🔹 3. Get Bookings Feature
Scenario: Fetch all bookings
  Given path 'bookings'
  When method GET
  Then status 200
  # We check that the response is an array
  And match response == '#[]'

# 🔹 4. HOD Approval Feature
Scenario: Approve booking by HOD
  # Need a real ID, so we create one first
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-05-20", timeSlots: ["11-12 PM"] }
  When method POST
  * def id = response.booking._id

  Given path 'bookings/approve/hod', id
  And request { hodSignature: "sign.png" }
  When method PUT
  Then status 200
  And match response.message == 'Approved by HOD'

# 🔹 5. Hall Manager Approval Feature
Scenario: Approve booking by hall manager
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-05-21", timeSlots: ["11-12 PM"] }
  When method POST
  * def id = response.booking._id

  Given path 'bookings/approve/hall', id
  When method PUT
  Then status 200
  And match response.message == 'Approved by Hall Manager'

# 🔹 6. Hall Manager Rejection Feature
Scenario: Reject booking with reason
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-05-22", timeSlots: ["11-12 PM"] }
  When method POST
  * def id = response.booking._id

  Given path 'bookings/reject/hall', id
  And request { reason: "Already booked" }
  When method PUT
  Then status 200
  And match response.message contains 'Rejected'

# 🔹 7. Full Workflow Test ⭐ (VERY IMPORTANT FOR VIVA)
Scenario: Complete booking lifecycle
  # Step 1: Create
  Given path 'bookings/create'
  And request { hall: "Main Auditorium", date: "2026-04-20", timeSlots: ["11-12 PM"] }
  When method POST
  Then status 200
  * def id = response.booking._id

  # Step 2: HOD Approve
  Given path 'bookings/approve/hod', id
  And request { hodSignature: "sign.png" }
  When method PUT
  Then status 200

  # Step 3: Hall Approve
  Given path 'bookings/approve/hall', id
  When method PUT
  Then status 200

# 🔹 8. Edge Case Tests (Minimum Required)
Scenario: Invalid booking ID
  Given path 'bookings/approve/hod/999999999999999999999999'
  When method PUT
  Then status 404
