# Employee Attendance Portal

A full-stack web application for employee attendance management built with React.js, Node.js, and PostgreSQL.

---

## Tech Stack

- **Frontend**: React.js (CRA), React Router v6, Axios, React Toastify
- **Backend**: Node.js, Express.js
- **Database**: PostgreSQL with Sequelize ORM
- **Auth**: Custom session token with 15-minute inactivity expiry

---

## Prerequisites

- Node.js >= 16.x
- npm >= 8.x
- PostgreSQL >= 13.x

---

## Project Structure

```
attendance-portal/
├── backend/
│   ├── config/          # Sequelize DB config
│   ├── controllers/     # Route handlers
│   ├── middleware/      # Auth middleware
│   ├── migrations/      # Sequelize migration files
│   ├── models/          # Sequelize models
│   ├── routes/          # Express routes
│   ├── .env.example
│   ├── package.json
│   └── server.js
├── frontend/
│   ├── public/
│   ├── src/
│   │   ├── components/  # Navbar, Layout, PrivateRoute
│   │   ├── context/     # AuthContext
│   │   ├── pages/       # Login, Dashboard, Timesheet, Leave
│   │   └── utils/       # Axios instance
│   ├── .env.example
│   └── package.json
└── database.sql         # Full schema + seed data
```

---

## Database Setup

### Option A — Using database.sql (recommended)

```bash
# 1. Create the database
psql -U postgres -c "CREATE DATABASE attendance_portal;"

# 2. Run the schema + seed script
psql -U postgres -d attendance_portal -f database.sql
```

### Option B — Using Sequelize migrations

```bash
cd backend
npm install

# Copy and fill in your .env
cp .env.example .env

# Run migrations
npx sequelize-cli db:migrate
```

---

## Environment Variables

### Backend — `backend/.env`

```env
PORT=5000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=attendance_portal
DB_USER=postgres
DB_PASSWORD=your_password
NODE_ENV=development
FRONTEND_URL=http://localhost:3000
```

### Frontend — `frontend/.env`

```env
REACT_APP_API_URL=http://localhost:5000/api
```

---

## Running the Application

### Backend

```bash
cd backend
npm install
cp .env.example .env
# Edit .env with your DB credentials
npm run dev      # development (nodemon)
# or
npm start        # production
```

The backend starts on **http://localhost:5000**

### Frontend

```bash
cd frontend
npm install
cp .env.example .env
npm start
```

The frontend starts on **http://localhost:3000**

---

## Demo Credentials

After running `database.sql`, the following users are available:

| Username     | Password     | Department  |
|-------------|-------------|-------------|
| john.doe    | password123 | Engineering |
| jane.smith  | password123 | Design      |
| alice.jones | password123 | Marketing   |

> **Note**: The seed file uses a bcrypt hash. If the hash doesn't match in your environment, generate a fresh one:
> ```js
> // In Node.js REPL
> const bcrypt = require('bcryptjs');
> console.log(await bcrypt.hash('password123', 10));
> ```
> Then update the `password_hash` values in `database.sql`.

---

## API Reference

### Auth
| Method | Endpoint          | Auth | Description        |
|--------|-------------------|------|--------------------|
| POST   | /api/auth/login   | No   | Login, get token   |
| POST   | /api/auth/logout  | Yes  | Invalidate session |
| GET    | /api/auth/me      | Yes  | Get current user   |

### Attendance
| Method | Endpoint                   | Auth | Description           |
|--------|----------------------------|------|-----------------------|
| GET    | /api/attendance/today      | Yes  | Today's check-in status |
| POST   | /api/attendance/check-in   | Yes  | Record check-in       |
| POST   | /api/attendance/check-out  | Yes  | Record check-out      |
| GET    | /api/attendance/timesheet  | Yes  | Fetch attendance history |

**Timesheet query params**: `month`, `year` OR `start_date`, `end_date`

### Leave
| Method | Endpoint            | Auth | Description               |
|--------|---------------------|------|---------------------------|
| POST   | /api/leave/apply    | Yes  | Submit leave request      |
| GET    | /api/leave/my-leaves | Yes | List all my leave requests |

---

## Session Token Behaviour

- On login, a UUID token is issued and stored in the `sessions` table.
- Every authenticated API request updates `last_activity_at`.
- If `last_activity_at` is more than **15 minutes** in the past, the session is invalidated and the API returns `401 TOKEN_EXPIRED`.
- The frontend's Axios interceptor catches all `401` responses and redirects to `/login`.
- Only one active session is allowed per user at a time — logging in on a new device invalidates previous sessions.

---

## Key Business Rules

- An employee can **check in only once per calendar day**.
- Check-out is only possible if the employee has checked in today and hasn't checked out yet.
- `total_hours` is computed automatically on check-out: `(check_out_time - check_in_time)` in hours, rounded to 2 decimal places.
- Leave requests are stored with `pending` status by default (admin approval not in scope).
