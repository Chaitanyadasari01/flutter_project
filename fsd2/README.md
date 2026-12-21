# GramSeva - Rural Information & Complaint Management System (MERN)

A full-stack web application designed for rural governance and citizen empowerment. It enables villagers to submit, track, and manage grievances related to essential civic infrastructure (Water, Roads, Electricity, Sanitation), while providing village administrators / Gram Panchayats with an intuitive dashboard.

---

## 🚀 Features

- **Citizen Complaint Registration**: Fast, intuitive form to report grievances with village details and issue categorization.
- **Categorization**: Specific tags for `Water`, `Roads`, `Electricity`, and `Sanitation`.
- **Status Tracking & Admin Control**: Track and update complaint status across `Pending`, `In Progress`, and `Resolved`.
- **Search & Filters**: Search by citizen name, village, or keywords, plus filter by category and status.
- **Analytics Overview**: Real-time counter cards showing total complaints, pending reviews, active investigations, and resolved issues.
- **RESTful API**: Clean Express.js backend with MongoDB Mongoose schemas and full validation.

---

## 📂 Project Structure

```text
fsd2/
├── backend/
│   ├── models/
│   │   └── Complaint.js         # Mongoose schema for complaints
│   ├── routes/
│   │   └── complaintRoutes.js   # GET, POST, PATCH (status), DELETE endpoints
│   ├── .env                     # Server port and MongoDB URI configuration
│   ├── .env.example             # Example environment file
│   ├── package.json
│   └── server.js                # Express server entry point & DB connection
│
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   │   ├── Header.jsx       # Navigation bar & online connectivity indicator
│   │   │   ├── StatsOverview.jsx# Metric cards
│   │   │   ├── ComplaintForm.jsx# Grievance registration form
│   │   │   ├── FilterBar.jsx    # Search and dropdown filters
│   │   │   ├── ComplaintCard.jsx# Individual complaint display with status changer
│   │   │   └── ComplaintList.jsx# Grievance list container
│   │   ├── services/
│   │   │   └── api.js           # API client integration
│   │   ├── App.jsx              # Main dashboard application
│   │   ├── index.css            # Responsive, modern styling
│   │   └── main.jsx
│   ├── index.html
│   ├── vite.config.js
│   └── package.json
│
└── README.md
```

---

## 🛠️ Getting Started

### 1. Prerequisites
- **Node.js** (v18+ recommended)
- **MongoDB** (Local MongoDB Community Server or MongoDB Atlas cloud connection string)

---

### 2. Backend Setup

```bash
cd backend
npm install
```

Ensure your `.env` file exists in `backend/`:
```env
PORT=5000
MONGODB_URI=mongodb://127.0.0.1:27017/gramseva
```
*(If using MongoDB Atlas, replace `MONGODB_URI` with your connection string).*

Start the backend server:
```bash
npm start
# or for auto-reloading dev mode:
npm run dev
```
The server will run on `http://localhost:5000`.

---

### 3. Frontend Setup

In a new terminal:
```bash
cd frontend
npm install
npm run dev
```
Open `http://localhost:3000` in your browser.

---

## 📡 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/` | API health check |
| `GET` | `/api/complaints` | Fetch all complaints (sorted newest first) |
| `POST` | `/api/complaints` | Submit a new complaint |
| `PATCH` | `/api/complaints/:id` | Update complaint status (`Pending`, `In Progress`, `Resolved`) |
| `DELETE`| `/api/complaints/:id` | Delete a complaint |
