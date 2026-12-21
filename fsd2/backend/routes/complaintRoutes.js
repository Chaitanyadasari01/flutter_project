const express = require('express');
const router = express.Router();
const Complaint = require('../models/Complaint');

// @route   GET /api/complaints
// @desc    Retrieve all submitted complaints
router.get('/', async (req, res) => {
  try {
    const complaints = await Complaint.find().sort({ createdAt: -1 });
    res.status(200).json({
      success: true,
      count: complaints.length,
      data: complaints,
    });
  } catch (error) {
    console.error('Error fetching complaints:', error.message);
    res.status(500).json({
      success: false,
      message: 'Failed to retrieve complaints. Please try again later.',
      error: error.message,
    });
  }
});

// @route   POST /api/complaints
// @desc    Submit a new complaint
router.post('/', async (req, res) => {
  try {
    const { name, village, category, description } = req.body;

    // Validate required fields
    if (!name || !village || !category || !description) {
      return res.status(400).json({
        success: false,
        message: 'All fields (name, village, category, description) are required.',
      });
    }

    // Validate category
    const validCategories = ['Water', 'Roads', 'Electricity', 'Sanitation'];
    if (!validCategories.includes(category)) {
      return res.status(400).json({
        success: false,
        message: `Invalid category. Must be one of: ${validCategories.join(', ')}`,
      });
    }

    // Create new complaint with default status 'Pending'
    const newComplaint = new Complaint({
      name: name.trim(),
      village: village.trim(),
      category,
      description: description.trim(),
      status: 'Pending',
    });

    const savedComplaint = await newComplaint.save();

    res.status(201).json({
      success: true,
      message: 'Complaint submitted successfully!',
      data: savedComplaint,
    });
  } catch (error) {
    console.error('Error creating complaint:', error.message);
    res.status(500).json({
      success: false,
      message: 'Failed to submit complaint. Please check your data and try again.',
      error: error.message,
    });
  }
});

// @route   PATCH /api/complaints/:id
// @desc    Update complaint status
router.patch('/:id', async (req, res) => {
  try {
    const { status } = req.body;
    const validStatuses = ['Pending', 'In Progress', 'Resolved'];
    if (status && !validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: `Invalid status. Must be one of: ${validStatuses.join(', ')}`,
      });
    }

    const updatedComplaint = await Complaint.findByIdAndUpdate(
      req.params.id,
      { status },
      { new: true, runValidators: true }
    );

    if (!updatedComplaint) {
      return res.status(404).json({
        success: false,
        message: 'Complaint not found.',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Complaint status updated successfully!',
      data: updatedComplaint,
    });
  } catch (error) {
    console.error('Error updating complaint:', error.message);
    res.status(500).json({
      success: false,
      message: 'Failed to update complaint status.',
      error: error.message,
    });
  }
});

// @route   DELETE /api/complaints/:id
// @desc    Delete a complaint
router.delete('/:id', async (req, res) => {
  try {
    const complaint = await Complaint.findByIdAndDelete(req.params.id);
    if (!complaint) {
      return res.status(404).json({
        success: false,
        message: 'Complaint not found.',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Complaint deleted successfully!',
      data: complaint,
    });
  } catch (error) {
    console.error('Error deleting complaint:', error.message);
    res.status(500).json({
      success: false,
      message: 'Failed to delete complaint.',
      error: error.message,
    });
  }
});

module.exports = router;
