const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000/api';

export const fetchComplaints = async () => {
  const response = await fetch(`${API_BASE_URL}/complaints`);
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.message || 'Failed to fetch complaints');
  }
  return data.data || [];
};

export const createComplaint = async (complaintData) => {
  const response = await fetch(`${API_BASE_URL}/complaints`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(complaintData),
  });
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.message || 'Failed to submit complaint');
  }
  return data.data;
};

export const updateComplaintStatus = async (id, status) => {
  const response = await fetch(`${API_BASE_URL}/complaints/${id}`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ status }),
  });
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.message || 'Failed to update complaint');
  }
  return data.data;
};

export const deleteComplaint = async (id) => {
  const response = await fetch(`${API_BASE_URL}/complaints/${id}`, {
    method: 'DELETE',
  });
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.message || 'Failed to delete complaint');
  }
  return data.data;
};
