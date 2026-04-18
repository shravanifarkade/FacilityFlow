package com.facilityflow;

import static io.restassured.RestAssured.*;
import static org.hamcrest.Matchers.*;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import io.restassured.http.ContentType;
import io.restassured.response.Response;

/**
 * White Box Unit Testing Suite using JUnit 5 and RestAssured.
 * These tests focus on the internal logic and edge cases of the FacilityFlow API.
 */
public class FacilityFlowTest {

    @BeforeAll
    public static void setup() {
        baseURI = "http://localhost:5000/api";
        // Clear database before running tests
        given().when().delete("/bookings/test/clear");
    }

    // --- USER LOGIC TESTS (White Box) ---

    @Test
    @DisplayName("UNIT: HOD Registration - Mandatory Department Logic")
    public void testHODMandatoryDepartment() {
        given()
            .contentType(ContentType.JSON)
            .body("{\"name\": \"HOD No Dept\", \"email\": \"nodept@test.com\", \"password\": \"123\", \"role\": \"hod\"}")
        .when()
            .post("/users/register")
        .then()
            .statusCode(400)
            .body("message", containsString("Department is required"));
    }

    @Test
    @DisplayName("UNIT: Hall Manager - Mandatory Hall Responsibility")
    public void testHallManagerMandatoryHall() {
        given()
            .contentType(ContentType.JSON)
            .body("{\"name\": \"Mgr No Hall\", \"email\": \"nohall@test.com\", \"password\": \"123\", \"role\": \"hallmanager\"}")
        .when()
            .post("/users/register")
        .then()
            .statusCode(400)
            .body("message", containsString("Hall Responsibility is required"));
    }

    @Test
    @DisplayName("UNIT: Registration - Duplicate HOD Detection")
    public void testDuplicateHODRegistration() {
        String body = "{\"name\": \"JUnit HOD\", \"email\": \"hod_junit@test.com\", \"password\": \"123\", \"role\": \"hod\", \"department\": \"Computer Science\"}";
        
        // First registration
        given().contentType(ContentType.JSON).body(body).post("/users/register");

        // Duplicate registration for same department should fail
        given()
            .contentType(ContentType.JSON)
            .body(body)
        .when()
            .post("/users/register")
        .then()
            .statusCode(400)
            .body("message", containsString("already registered"));
    }

    // --- BOOKING LOGIC TESTS (White Box) ---

    @Test
    @DisplayName("UNIT: Booking - Conflict Detection Logic")
    public void testBookingConflictLogic() {
        // 1. Create a hall manager for the hall
        given().contentType(ContentType.JSON)
               .body("{\"name\": \"Conflict Mgr\", \"email\": \"cmgr@test.com\", \"password\": \"123\", \"role\": \"hallmanager\", \"hallResponsibility\": \"Main Hall\"}")
               .post("/users/register");

        String bookingData = "{\"hall\": \"Main Hall\", \"date\": \"2026-12-25\", \"timeSlots\": [\"10:00 AM - 11:00 AM\"]}";

        // 2. Create first booking and approve it (conflict only checks for approved bookings)
        Response res = given().contentType(ContentType.JSON).body(bookingData).post("/bookings/create");
        String bId = res.jsonPath().getString("booking._id");

        given().contentType(ContentType.JSON).body("{\"hodSignature\": \"SIG\"}")
               .put("/bookings/approve/hod/" + bId);

        // 3. Try to book the same slot
        given()
            .contentType(ContentType.JSON)
            .body(bookingData)
        .when()
            .post("/bookings/create")
        .then()
            .statusCode(400)
            .body("message", containsString("already booked"));
    }

    @Test
    @DisplayName("UNIT: Booking - Status Transition (Pending -> HOD Approved)")
    public void testStatusTransitionToHOD() {
        String bookingData = "{\"hall\": \"Main Hall\", \"date\": \"2026-12-26\", \"timeSlots\": [\"10:00 AM - 11:00 AM\"]}";
        
        Response res = given().contentType(ContentType.JSON).body(bookingData).post("/bookings/create");
        String bId = res.jsonPath().getString("booking._id");

        given()
            .contentType(ContentType.JSON)
            .body("{\"hodSignature\": \"HOD_SIG\"}")
        .when()
            .put("/bookings/approve/hod/" + bId)
        .then()
            .statusCode(200)
            .body("message", equalTo("Approved by HOD"));
    }

    @Test
    @DisplayName("UNIT: Booking - Hall Manager Rejection Logic")
    public void testRejectionLogic() {
        String bookingData = "{\"hall\": \"Main Hall\", \"date\": \"2026-12-27\", \"timeSlots\": [\"10:00 AM - 11:00 AM\"]}";
        
        Response res = given().contentType(ContentType.JSON).body(bookingData).post("/bookings/create");
        String bId = res.jsonPath().getString("booking._id");

        given()
            .contentType(ContentType.JSON)
            .body("{\"reason\": \"Maintenance\"}")
        .when()
            .put("/bookings/reject/hall/" + bId)
        .then()
            .statusCode(200)
            .body("message", containsString("Rejected"));
    }

    @Test
    @DisplayName("EDGE: Booking - Non-existent ID Handling")
    public void testNonExistentID() {
        given()
        .when()
            .get("/bookings/69e3733a107d4c869f2d90ab") // Valid format, non-existent ID
        .then()
            .statusCode(404);
    }
}
