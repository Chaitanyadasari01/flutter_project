const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const dotenv = require('dotenv');

// Load environment variables
dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;
const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/gramseva';

// Middlewares
app.use(cors());
app.use(express.json());

// Health check endpoint
app.get('/', (req, res) => {
  res.status(200).json({
    message: 'GramSeva API is running smoothly.',
    status: 'Active',
    endpoints: {
      getComplaints: 'GET /api/complaints',
      submitComplaint: 'POST /api/complaints',
    },
  });
});

// Routes
const complaintRoutes = require('./routes/complaintRoutes');
app.use('/api/complaints', complaintRoutes);

// Fallback 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API route not found.',
  });
});

// Database connection & Server start
mongoose
  .connect(MONGODB_URI)
  .then(() => {
    console.log('-------------------------------------------');
    console.log('✓ Successfully connected to MongoDB Database');
    console.log(`✓ Database URI: ${MONGODB_URI}`);
    console.log('-------------------------------------------');
  })
  .catch((err) => {
    console.error('✗ MongoDB Connection Error:', err.message);
    console.log('Tip: Ensure MongoDB is running locally (e.g. via MongoDB Compass/Service) or supply a valid MONGODB_URI in backend/.env');
  });

app.listen(PORT, () => {
  console.log(`✓ GramSeva Backend Server is listening on http://localhost:${PORT}`);
});
