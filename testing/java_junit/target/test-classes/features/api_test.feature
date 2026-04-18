Feature: Comprehensive Facility Flow API Testing (Assignment 9)

Background:
  * url 'http://localhost:5000/api'
  * path 'bookings/test/clear'
  * method delete
  * def testUser = { name: 'Karate Test', email: 'karate@test.com', password: '123', role: 'student' }

# --- USER MODULE TESTS ---

Scenario: EDGE: Registration with missing fields should fail
  Given path 'users/register'
  And request { email: 'incomplete@test.com' }
  When method post
  Then status 400

Scenario: EDGE: Registration with duplicate HOD for same department
  # 1. Register first
  Given path 'users/register'
  And request { name: 'Dup HOD', email: 'dup@test.com', password: '123', role: 'hod', department: 'it' }
  When method post
  
  # 2. Try to register same department again
  Given path 'users/register'
  And request { name: 'Another HOD', email: 'another@test.com', password: '123', role: 'hod', department: 'it' }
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

# --- BOOKING MODULE TESTS ---

Scenario: EDGE: Booking a hall that does not exist
  Given path 'bookings/create'
  And request { hall: 'Non Existent Hall', date: '2026-12-01', timeSlots: ['10:00 AM - 11:00 AM'] }
  When method post
  Then status 400
  And match response.message contains 'No hall manager found'

Scenario: GOLDEN PATH: Full booking lifecycle
  # 1. Create Booking (Status: Pending)
  Given path 'bookings/create'
  And request { hall: 'Main Auditorium', date: '2026-11-11', timeSlots: ['10:00 AM - 11:00 AM'], eventName: 'Golden Path Event' }
  When method post
  Then status 200
  * def bId = response.booking._id
  And match response.booking.status == 'Pending'

  # 2. HOD Approval
  Given path 'bookings/approve/hod', bId
  And request { hodSignature: 'SIGNED' }
  When method put
  Then status 200

  # 3. Hall Manager Approval
  Given path 'bookings/approve/hall', bId
  And request {}
  When method put
  Then status 200
  And match response.message == 'Approved by Hall Manager'

Scenario: CRUD: Create, View, and Delete
  Given path 'bookings/create'
  And request { hall: 'Main Auditorium', date: '2026-07-01', timeSlots: ['02:00 PM - 03:00 PM'], eventName: 'CRUD Test' }
  When method post
  Then status 200
  * def delId = response.booking._id

  Given path 'bookings', delId
  When method delete
  Then status 200
  And match response.message == 'Booking deleted successfully'

Scenario Outline: DATA-DRIVEN: Duplicate Detection
  # 1. Pre-register
  Given path 'users/register'
  And request { name: '<name>', email: '<email>', password: '123', role: '<role>', department: '<department>', hallResponsibility: '<hallResponsibility>' }
  When method post
  
  # 2. Check Duplicate
  Given path 'users/register'
  And request { name: '<name>', email: '<email>', password: '123', role: '<role>', department: '<department>', hallResponsibility: '<hallResponsibility>' }
  When method post
  Then status 400
  And match response.message contains 'already'

  Examples:
    | name     | email           | role        | department | hallResponsibility |
    | Bulk HOD | bulk@test.com   | hod         | CSE        |                    |
    | Bulk Mgr | bulkmgr@test.com| hallmanager |            | Main Auditorium    |
