const mongoose = require('mongoose');

// Schema for village citizen complaints
const complaintSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Please enter citizen name'],
      trim: true,
    },
    village: {
      type: String,
      required: [true, 'Please enter village name'],
      trim: true,
    },
    category: {
      type: String,
      required: [true, 'Please select a complaint category'],
      enum: {
        values: ['Water', 'Roads', 'Electricity', 'Sanitation'],
        message: '{VALUE} is not a valid category. Choose from Water, Roads, Electricity, Sanitation',
      },
    },
    description: {
      type: String,
      required: [true, 'Please enter complaint description'],
      trim: true,
    },
    status: {
      type: String,
      default: 'Pending',
      enum: ['Pending', 'In Progress', 'Resolved'],
    },
    createdAt: {
      type: Date,
      default: Date.now,
    },
  },
  {
    // Enable virtuals or timestamps if needed
    versionKey: false,
  }
);

module.exports = mongoose.model('Complaint', complaintSchema);
