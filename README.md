# 🚀 Rails Background Processing Service

## 📌 Objective

This project demonstrates a backend service built with Ruby on Rails that:

* Processes incoming API requests asynchronously
* Handles real-world edge cases (failures, retries, concurrency)
* Avoids duplicate processing using idempotency
* Uses background jobs for scalable execution

---

## 🧱 System Overview

The system:

1. Accepts API requests
2. Stores request data in the database with a status
3. Enqueues a background job
4. Processes the request asynchronously
5. Updates the status based on success/failure

---

## ⚙️ Tech Stack

* Ruby on Rails
* Sidekiq (Background Jobs)
* Redis (Queue Backend)
* PostgreSQL / SQLite (Database)

---

## 📦 Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/payaljain-tech/request-processor.git
cd request-processor
```

---

### 2. Install Dependencies

```bash
bundle install
```

---

### 3. Install & Start Redis

```bash
brew install redis
brew services start redis
```

Verify:

```bash
redis-cli ping
```

Expected:

```
PONG
```

---

### 4. Setup Database

```bash
rails db:create
rails db:migrate
```

---

## ▶️ Running the Application

### Start Rails Server

```bash
rails server
```

---

### Start Sidekiq

```bash
bundle exec sidekiq
```

---

## 🌐 API Usage (cURL)

### 🔹 1. Submit Request for Processing

```bash
curl -X POST http://127.0.0.1:3000/api/requests/1/cancel -H "Idempotency-Key: abc123" -H "Content-Type: application/json"
```

✅ This will:

* Validate request
* Store it in DB
* Enqueue background job

---

### 🔹 2. Fetch Request Status

```bash
curl -X GET http://localhost:3000/api/requests/:id
```

---

### 🔹 3. Cancel Request

```bash
curl -X POST http://localhost:3000/api/requests/:id/cancel
```


Response example:

```json
{
  "request_id": "unique-id-123",
  "status": "completed",
  "result": "processed output"
}
```


---

## 🧠 Key Design Considerations

### ✅ Idempotency

* Each request uses a unique `request_id`
* Duplicate requests return existing result instead of reprocessing

---

### 🔁 Retry Logic

* Failed jobs are retried automatically via Sidekiq
* No duplicate execution due to idempotency safeguards

---

### ⚠️ Failure Handling

* Errors are logged
* Status updated to `failed`
* Retry attempts tracked

---

### ⚡ Concurrency Handling

* Database-level constraints prevent duplicate records
* Race conditions handled using:

  * Unique indexes
  * Transactions / locking

---

### 🛑 Cancellation Handling

* Requests can be marked as cancelled
* Worker checks status before processing


## ⚡ Quick Start

```bash
bundle install
brew services start redis
rails db:create db:migrate
rails server
bundle exec sidekiq
```

Then run:

```bash
curl -X POST http://localhost:3000/api/v1/process \
  -H "Content-Type: application/json" \
  -d '{"request_id":"123","data":"test"}'
```

