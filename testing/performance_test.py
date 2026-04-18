import requests
import time
import statistics

# Assignment 8: Performance Testing for Facility Flow API

BASE_URL = "http://localhost:5000/api"

def test_api_performance(endpoint, method="GET", data=None, iterations=10):
    print(f"Starting Performance Test for: {method} {endpoint}")
    latencies = []
    
    for i in range(iterations):
        start_time = time.time()
        try:
            if method == "GET":
                response = requests.get(f"{BASE_URL}{endpoint}")
            elif method == "POST":
                response = requests.post(f"{BASE_URL}{endpoint}", json=data)
            
            latency = (time.time() - start_time) * 1000  # in ms
            latencies.append(latency)
            print(f"  Iteration {i+1}: {latency:.2f} ms (Status: {response.status_code})")
        except Exception as e:
            print(f"  Iteration {i+1}: FAILED ({e})")
            
    if latencies:
        print("\nPerformance Results:")
        print(f"  Average Latency: {statistics.mean(latencies):.2f} ms")
        print(f"  Median Latency:  {statistics.median(latencies):.2f} ms")
        print(f"  Min Latency:     {min(latencies):.2f} ms")
        print(f"  Max Latency:     {max(latencies):.2f} ms")
        print(f"  Total Requests:  {len(latencies)}")
    else:
        print("No successful requests recorded.")

if __name__ == "__main__":
    # Test performance of User Login
    login_data = {"email": "hod_it@test.com", "password": "password123", "role": "hod"}
    test_api_performance("/users/login", method="POST", data=login_data, iterations=20)
    
    # Test performance of Fetching Bookings
    test_api_performance("/bookings", method="GET", iterations=20)
