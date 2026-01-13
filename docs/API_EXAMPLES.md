# API Examples

This document provides practical examples of using the DevOps Demo API.

## Using cURL

### Health Check

```bash
curl -X GET http://localhost:8000/health
```

**Response:**

```json
{
  "status": "healthy",
  "timestamp": "2026-01-12T10:30:00.123456"
}
```

### Get All Items (Empty)

```bash
curl -X GET http://localhost:8000/items
```

**Response:**

```json
[]
```

### Create an Item

```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop",
    "description": "High-performance gaming laptop",
    "price": 1299.99
  }'
```

**Response:**

```json
{
  "id": "123e4567-e89b-12d3-a456-426614174000",
  "name": "Laptop",
  "description": "High-performance gaming laptop",
  "price": 1299.99
}
```

### Create Multiple Items

```bash
# Item 1: Laptop
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Laptop", "description": "Gaming laptop", "price": 1299.99}'

# Item 2: Mouse
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Mouse", "description": "Wireless gaming mouse", "price": 79.99}'

# Item 3: Keyboard
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Keyboard", "description": "Mechanical keyboard", "price": 149.99}'
```

### Get All Items (With Data)

```bash
curl -X GET http://localhost:8000/items
```

**Response:**

```json
[
  {
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "name": "Laptop",
    "description": "Gaming laptop",
    "price": 1299.99
  },
  {
    "id": "223e4567-e89b-12d3-a456-426614174001",
    "name": "Mouse",
    "description": "Wireless gaming mouse",
    "price": 79.99
  },
  {
    "id": "323e4567-e89b-12d3-a456-426614174002",
    "name": "Keyboard",
    "description": "Mechanical keyboard",
    "price": 149.99
  }
]
```

### View Metrics

```bash
curl http://localhost:8000/metrics
```

**Response (excerpt):**

```
# HELP api_requests_total Total API requests
# TYPE api_requests_total counter
api_requests_total{endpoint="/health",method="GET",status="200"} 42.0
api_requests_total{endpoint="/items",method="GET",status="200"} 15.0
api_requests_total{endpoint="/items",method="POST",status="201"} 8.0

# HELP api_request_duration_seconds Request duration
# TYPE api_request_duration_seconds histogram
api_request_duration_seconds_bucket{endpoint="/items",method="GET",le="0.005"} 10.0
api_request_duration_seconds_bucket{endpoint="/items",method="GET",le="0.01"} 14.0
api_request_duration_seconds_sum{endpoint="/items",method="GET"} 0.0892
api_request_duration_seconds_count{endpoint="/items",method="GET"} 15.0
```

### Validation Errors

#### Empty Name

```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "", "description": "Test", "price": 10.0}'
```

**Response (422):**

```json
{
  "detail": [
    {
      "loc": ["body", "name"],
      "msg": "Name cannot be empty",
      "type": "value_error"
    }
  ]
}
```

#### Negative Price

```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Item", "description": "Test", "price": -10.0}'
```

**Response (422):**

```json
{
  "detail": [
    {
      "loc": ["body", "price"],
      "msg": "ensure this value is greater than 0",
      "type": "value_error.number.not_gt"
    }
  ]
}
```

#### Missing Fields

```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Item"}'
```

**Response (422):**

```json
{
  "detail": [
    {
      "loc": ["body", "description"],
      "msg": "field required",
      "type": "value_error.missing"
    },
    {
      "loc": ["body", "price"],
      "msg": "field required",
      "type": "value_error.missing"
    }
  ]
}
```

---

## Using Python

### Installation

```bash
pip install requests
```

### Basic Usage

```python
import requests

BASE_URL = "http://localhost:8000"

# Health check
response = requests.get(f"{BASE_URL}/health")
print(response.json())

# Create item
item_data = {
    "name": "Laptop",
    "description": "Gaming laptop",
    "price": 1299.99
}
response = requests.post(f"{BASE_URL}/items", json=item_data)
print(response.json())

# Get all items
response = requests.get(f"{BASE_URL}/items")
print(response.json())
```

### With Error Handling

```python
import requests

def create_item(name, description, price):
    """Create an item with error handling"""
    url = "http://localhost:8000/items"
    data = {
        "name": name,
        "description": description,
        "price": price
    }

    try:
        response = requests.post(url, json=data)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.HTTPError as e:
        print(f"HTTP Error: {e}")
        print(f"Response: {response.json()}")
        return None
    except requests.exceptions.RequestException as e:
        print(f"Request Error: {e}")
        return None

# Usage
item = create_item("Laptop", "Gaming laptop", 1299.99)
if item:
    print(f"Created item with ID: {item['id']}")
```

### Batch Creation

```python
import requests

def create_multiple_items(items):
    """Create multiple items"""
    url = "http://localhost:8000/items"
    created_items = []

    for item in items:
        response = requests.post(url, json=item)
        if response.status_code == 201:
            created_items.append(response.json())
            print(f"✓ Created: {item['name']}")
        else:
            print(f"✗ Failed: {item['name']}")

    return created_items

# Sample data
items = [
    {"name": "Laptop", "description": "Gaming laptop", "price": 1299.99},
    {"name": "Mouse", "description": "Wireless mouse", "price": 79.99},
    {"name": "Keyboard", "description": "Mechanical keyboard", "price": 149.99},
    {"name": "Monitor", "description": "4K monitor", "price": 499.99},
]

created = create_multiple_items(items)
print(f"\nCreated {len(created)} items")
```

---

## Using JavaScript (Node.js)

### Installation

```bash
npm install axios
```

### Basic Usage

```javascript
const axios = require("axios");

const BASE_URL = "http://localhost:8000";

async function main() {
  // Health check
  const health = await axios.get(`${BASE_URL}/health`);
  console.log("Health:", health.data);

  // Create item
  const itemData = {
    name: "Laptop",
    description: "Gaming laptop",
    price: 1299.99,
  };
  const created = await axios.post(`${BASE_URL}/items`, itemData);
  console.log("Created:", created.data);

  // Get all items
  const items = await axios.get(`${BASE_URL}/items`);
  console.log("Items:", items.data);
}

main().catch(console.error);
```

### With Error Handling

```javascript
const axios = require("axios");

async function createItem(name, description, price) {
  try {
    const response = await axios.post("http://localhost:8000/items", {
      name,
      description,
      price,
    });
    return response.data;
  } catch (error) {
    if (error.response) {
      // Server responded with error
      console.error("Validation Error:", error.response.data);
    } else {
      // Network or other error
      console.error("Request Error:", error.message);
    }
    return null;
  }
}

// Usage
createItem("Laptop", "Gaming laptop", 1299.99).then((item) => {
  if (item) {
    console.log(`Created item with ID: ${item.id}`);
  }
});
```

---

## Load Testing

### Using Apache Bench

```bash
# 1000 requests, 10 concurrent
ab -n 1000 -c 10 http://localhost:8000/health

# POST requests
ab -n 100 -c 5 -p item.json -T application/json http://localhost:8000/items
```

**item.json:**

```json
{
  "name": "Test Item",
  "description": "Load test item",
  "price": 99.99
}
```

### Using Python

```python
import requests
import time
from concurrent.futures import ThreadPoolExecutor

def make_request():
    response = requests.get("http://localhost:8000/health")
    return response.status_code

def load_test(num_requests, num_threads):
    start_time = time.time()

    with ThreadPoolExecutor(max_workers=num_threads) as executor:
        results = list(executor.map(lambda _: make_request(), range(num_requests)))

    duration = time.time() - start_time
    success_count = sum(1 for r in results if r == 200)

    print(f"Requests: {num_requests}")
    print(f"Success: {success_count}")
    print(f"Duration: {duration:.2f}s")
    print(f"RPS: {num_requests/duration:.2f}")

# Run load test
load_test(1000, 10)
```

---

## Monitoring with Prometheus

### Query Examples

```promql
# Request rate (per second)
rate(api_requests_total[5m])

# Request rate by endpoint
sum by (endpoint) (rate(api_requests_total[5m]))

# 95th percentile latency
histogram_quantile(0.95, rate(api_request_duration_seconds_bucket[5m]))

# Error rate
sum(rate(api_requests_total{status=~"5.."}[5m]))
  / sum(rate(api_requests_total[5m]))

# Total requests in last hour
increase(api_requests_total[1h])
```

### Access Prometheus UI

```bash
# With docker-compose
docker-compose up -d
open http://localhost:9090

# Query metrics
# Graph → Enter query → Execute
```

---

## Testing Observability

### View Structured Logs

```bash
# Run application
python -m app.main 2>&1 | jq .

# Make requests
curl http://localhost:8000/health
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Test", "description": "Test item", "price": 10.0}'

# Logs will show:
# - Request started
# - Request completed
# - Trace ID
# - Duration
```

### Extract Trace ID

```bash
# Capture trace ID
TRACE_ID=$(curl -s -i http://localhost:8000/health | grep X-Trace-ID | cut -d' ' -f2)
echo "Trace ID: $TRACE_ID"

# Search logs for trace ID
docker-compose logs api | grep $TRACE_ID
```

---

## CI/CD Testing

### Trigger GitHub Actions

```bash
# Push to trigger CI/CD
git add .
git commit -m "feat: add new feature"
git push origin main

# View workflow
gh workflow view
gh run list
gh run watch
```

### Local CI/CD Simulation

```bash
# Run all checks locally
./ci-local.sh

# Or manually:
pytest tests/ -v --cov=app
bandit -r app/
docker build -t devops-api:test .
```

---

**For more examples, see the [README](../README.md)**
