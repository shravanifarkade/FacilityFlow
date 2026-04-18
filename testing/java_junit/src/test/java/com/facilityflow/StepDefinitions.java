package com.facilityflow;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.When;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.And;
import io.restassured.RestAssured;
import io.restassured.response.Response;
import io.restassured.specification.RequestSpecification;
import static org.hamcrest.Matchers.*;

import java.util.Map;

public class StepDefinitions {
    private Response response;
    private RequestSpecification request = RestAssured.given().contentType("application/json");
    private String baseUrl = "http://localhost:5000/api";
    private String currentPath = "";
    private static String bookingId;

    @Given("url {string}")
    public void setBaseUrl(String url) {
        this.baseUrl = url;
    }

    @Given("path {string}")
    public void setPath(String path) {
        this.currentPath = "/" + path;
    }

    @Given("path {string}, {string}")
    public void setPathWithId(String path, String id) {
        if (id.equals("bookingId")) id = bookingId;
        this.currentPath = "/" + path + "/" + id;
    }

    @And("request {string}")
    public void setRequestBody(String body) {
        request.body(body);
    }

    @And("request")
    public void setRequestBodyDocString(String body) {
        request.body(body);
    }

    @When("method post")
    public void methodPost() {
        response = request.post(baseUrl + currentPath);
        checkAndStoreBookingId();
    }

    @When("method get")
    public void methodGet() {
        response = request.get(baseUrl + currentPath);
    }

    @When("method delete")
    public void methodDelete() {
        response = request.delete(baseUrl + currentPath);
    }

    @Then("status {int}")
    public void checkStatus(int status) {
        response.then().statusCode(status);
    }

    @And("match response.message contains {string}")
    public void checkMessageContains(String text) {
        response.then().body("message", containsString(text));
    }

    @And("match response.message == {string}")
    public void checkMessageExact(String text) {
        response.then().body("message", equalTo(text));
    }

    @And("match response[*]._id contains bookingId")
    public void checkIdInList() {
        response.then().body("_id", hasItem(bookingId));
    }

    private void checkAndStoreBookingId() {
        try {
            String id = response.jsonPath().getString("booking._id");
            if (id != null) bookingId = id;
        } catch (Exception e) {
            // Not a booking response, ignore
        }
    }
}
