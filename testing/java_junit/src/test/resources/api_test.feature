Feature: Comprehensive Facility Flow API Testing (Assignment 9)

Background:
  * url 'http://localhost:5000/api'
  * def testUser = { name: 'Karate Test', email: 'karate@test.com', password: '123', role: 'student' }

# --- USER MODULE TESTS ---

Scenario: EDGE: Registration with missing fields should fail
  Given path 'users/register'
  And request { email: 'incomplete@test.com' }
  When method post
  Then status 400

Scenario: EDGE: Registration with duplicate HOD for same department (Case Insensitive)
  Given path 'users/register'
  And request { name: 'Dup HOD', email: 'dup@test.com', password: '123', role: 'hod', department: 'it' }
  When method post
  Then status 400
  And match response.message contains 'already registered'

Scenario Outline: EDGE: Login with invalid data
  Given path 'users/login'
  And request { email: '<email>', password: '<password>', role: '<role>' }
  When method post
  Then status 400
  And match response.message == '<expected>'

  Examples:
    | email             | password    | role    | expected                             |
    | hod_it@test.com   | wrong       | hod     | Invalid credentials or role mismatch |
    | hod_it@test.com   | password123 | student | Invalid credentials or role mismatch |
    | nonexitent@test.com| 123         | student | Invalid credentials or role mismatch |

# --- BOOKING MODULE TESTS ---

Scenario: EDGE: Booking a hall that does not exist in the system (No Manager)
  Given path 'bookings/create'
  And request { hall: 'Non Existent Hall', date: '2026-12-01', timeSlots: ['10:00 AM - 11:00 AM'] }
  When method post
  Then status 400
  And match response.message contains 'No hall manager found'

Scenario: EDGE: Prevent duplicate booking for the same slot
  # Assuming slot is already booked locally
  Given path 'bookings/create'
  And request { hall: 'Main Auditorium', date: '2026-05-01', timeSlots: ['10:00 AM - 11:00 AM'], eventName: 'Duplicate Slot Event' }
  When method post
  Then status 400
  And match response.message contains 'already booked'

Scenario: CRUD: Create, View, and Delete a booking
  # 1. Create
  Given path 'bookings/create'
  And request { hall: 'Main Auditorium', date: '2026-07-01', timeSlots: ['02:00 PM - 03:00 PM'], eventName: 'Karate CRUD' }
  When method post
  Then status 200
  * def bookingId = response.booking._id

  # 2. View All
  Given path 'bookings'
  When method get
  Then status 200
  And match response[*]._id contains bookingId

  # 3. Delete
  Given path 'bookings', bookingId
  When method delete
  Then status 200
  And match response.message == 'Booking deleted successfully'

Scenario Outline: DATA-DRIVEN: Bulk registration validation for different roles
  Given path 'users/register'
  And request { name: '<name>', email: '<email>', password: '123', role: '<role>' }
  When method post
  Then status 400
  And match response.message contains 'already registered'

  Examples:
    | name        | email            | role        |
    | Original HOD| original@test.com| hod         |
    | Manager X   | managerx@test.com| hallmanager |
