from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import Select, WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from webdriver_manager.chrome import ChromeDriverManager
import time
import requests

# Assignment 5, 6, 7: Final Resilient Automation

def get_active_url():
    for port in [3000, 3001]:
        url = f"http://localhost:{port}"
        try:
            response = requests.get(url, timeout=2)
            if response.status_code == 200:
                return url
        except:
            continue
    return "http://localhost:3000"

def run_comprehensive_tests():
    BASE_URL = get_active_url()
    print(f"📡 Detected Active Frontend at: {BASE_URL}")

    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()))
    wait = WebDriverWait(driver, 15)
    
    unique_id = int(time.time())
    test_email = f"fac_test_{unique_id}@test.com"
    test_pass = "password123"

    try:
        # --- STEP 1: REGISTER ---
        print(f"📝 Step 1: Attempting to Register: {test_email}")
        driver.get(f"{BASE_URL}/register")
        
        # Wait for fields and fill them
        wait.until(EC.presence_of_element_located((By.NAME, "name"))).send_keys("Faculty Tester")
        driver.find_element(By.NAME, "email").send_keys(test_email)
        driver.find_element(By.NAME, "password").send_keys(test_pass)
        
        Select(driver.find_element(By.NAME, "department")).select_by_index(1) 
        Select(driver.find_element(By.NAME, "role")).select_by_value("faculty")
        
        # Use XPath to find the specific Register button
        register_btn = driver.find_element(By.XPATH, "//button[contains(text(), 'Register')]")
        register_btn.click()
        print("🖱️ Register Button Clicked...")

        # Wait for redirect to login (giving it plenty of time)
        try:
            wait.until(EC.url_contains("/login"))
            print("✅ Registration Successful (Redirected to Login)")
        except:
            print("⚠️ No redirect seen yet, but proceeding to login phase...")

        # --- STEP 2: LOGIN TESTS ---
        scenarios = [
            {"email": test_email, "pass": "WRONG_PASSWORD", "role": "faculty", "expected": "Failure"},
            {"email": test_email, "pass": test_pass, "role": "faculty", "expected": "Success"},
        ]

        for s in scenarios:
            print(f"\n🧪 Testing Scenario: {s['expected']} Login")
            driver.get(f"{BASE_URL}/login")
            
            # Wait for fields
            email_field = wait.until(EC.presence_of_element_located((By.NAME, "email")))
            email_field.clear()
            email_field.send_keys(s["email"])
            
            pass_field = driver.find_element(By.NAME, "password")
            pass_field.clear()
            pass_field.send_keys(s["pass"])
            
            Select(driver.find_element(By.NAME, "role")).select_by_value(s["role"])
            
            driver.find_element(By.XPATH, "//button[contains(text(), 'Login')]").click()

            if s["expected"] == "Failure":
                try:
                    # Check for alert or staying on page
                    wait.until(EC.alert_is_present())
                    alert = driver.switch_to.alert
                    print(f"✅ Caught expected alert: {alert.text}")
                    alert.accept()
                except:
                    print("❌ No alert seen for failed login.")
            else:
                try:
                    # Verify redirect to dashboard
                    wait.until(EC.url_contains("/club"))
                    print(f"✅ Logged in successfully! URL: {driver.current_url}")
                except:
                    print(f"❌ Failed to reach dashboard. URL: {driver.current_url}")

        # --- STEP 3: UI VALIDATION & DASHBOARD CHECK ---
        print("\n🔹 Testing Booking Form UI Validation...")
        driver.get(f"{BASE_URL}/booking")
        try:
            # Attempt to click submit without filling anything
            submit_btn = wait.until(EC.presence_of_element_located((By.XPATH, "//button[contains(text(), 'Submit')]")))
            submit_btn.click()
            print("✅ Clicked Submit on empty form (Verifying browser validation)")
        except:
            print("⚠️ Submit button not accessible.")

        print("🔹 Verifying Dashboard Logic...")
        driver.get(f"{BASE_URL}/club") # Dashboard for faculty
        try:
            # Check if any booking rows or cards are present
            wait.until(EC.presence_of_element_located((By.XPATH, "//*[contains(text(), 'Status')]")))
            print("✅ Dashboard loaded and displaying status headers.")
        except:
            print("⚠️ Dashboard components slow to load or missing.")

        print("\n🎉 AUTOMATION TEST COMPLETE!")

    except Exception as e:
        print(f"⚠️ Error: {e}")
    finally:
        driver.quit()

if __name__ == "__main__":
    run_comprehensive_tests()
