import React, { useState, useEffect, useMemo } from 'react';
import Header from './components/Header';
import StatsOverview from './components/StatsOverview';
import ComplaintForm from './components/ComplaintForm';
import FilterBar from './components/FilterBar';
import ComplaintList from './components/ComplaintList';
import {
  fetchComplaints,
  createComplaint,
  updateComplaintStatus,
  deleteComplaint,
} from './services/api';

export default function App() {
  const [complaints, setComplaints] = useState([]);
  const [loading, setLoading] = useState(true);
  const [apiError, setApiError] = useState(null);
  const [isOnline, setIsOnline] = useState(true);

  // Filters state
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('All');
  const [selectedStatus, setSelectedStatus] = useState('All');

  // Load complaints
  const loadComplaints = async () => {
    try {
      setLoading(true);
      setApiError(null);
      const data = await fetchComplaints();
      setComplaints(data);
      setIsOnline(true);
    } catch (err) {
      console.error(err);
      setApiError(err.message || 'Could not connect to backend server');
      setIsOnline(false);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadComplaints();
  }, []);

  // Handle new submission
  const handleCreateComplaint = async (newComplaintData) => {
    const saved = await createComplaint(newComplaintData);
    setComplaints((prev) => [saved, ...prev]);
    setIsOnline(true);
  };

  // Handle status update
  const handleStatusUpdate = async (id, newStatus) => {
    try {
      const updated = await updateComplaintStatus(id, newStatus);
      setComplaints((prev) =>
        prev.map((c) => (c._id === id ? { ...c, status: updated.status } : c))
      );
    } catch (err) {
      alert(`Error updating status: ${err.message}`);
    }
  };

  // Handle delete
  const handleDeleteComplaint = async (id) => {
    try {
      await deleteComplaint(id);
      setComplaints((prev) => prev.filter((c) => c._id !== id));
    } catch (err) {
      alert(`Error deleting complaint: ${err.message}`);
    }
  };

  // Filter complaints
  const filteredComplaints = useMemo(() => {
    return complaints.filter((item) => {
      // Category filter
      if (selectedCategory !== 'All' && item.category !== selectedCategory) {
        return false;
      }
      // Status filter
      if (selectedStatus !== 'All' && item.status !== selectedStatus) {
        return false;
      }
      // Search term
      if (searchTerm.trim() !== '') {
        const query = searchTerm.toLowerCase();
        const matchesName = item.name?.toLowerCase().includes(query);
        const matchesVillage = item.village?.toLowerCase().includes(query);
        const matchesDesc = item.description?.toLowerCase().includes(query);
        return matchesName || matchesVillage || matchesDesc;
      }
      return true;
    });
  }, [complaints, searchTerm, selectedCategory, selectedStatus]);

  return (
    <div className="app-container">
      <Header isOnline={isOnline} />

      <main className="main-content">
        {/* Top metrics summary */}
        <StatsOverview complaints={complaints} />

        {/* Form and Complaints Feed */}
        <div className="layout-grid">
          <div>
            <ComplaintForm onSubmitSuccess={handleCreateComplaint} />
          </div>

          <div>
            <div className="panel-card" style={{ marginBottom: '1.5rem', padding: '1.25rem 1.5rem' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '1rem' }}>
                <h3 style={{ fontSize: '1.15rem', fontWeight: 700, color: 'var(--text-main)' }}>
                  Village Grievances ({filteredComplaints.length})
                </h3>
                <button
                  type="button"
                  onClick={loadComplaints}
                  style={{
                    background: 'none',
                    border: '1px solid var(--border)',
                    padding: '0.4rem 0.8rem',
                    borderRadius: 'var(--radius-md)',
                    cursor: 'pointer',
                    fontSize: '0.8rem',
                    fontWeight: 600,
                    color: 'var(--text-muted)',
                  }}
                  title="Reload complaints list"
                >
                  🔄 Refresh
                </button>
              </div>

              <FilterBar
                searchTerm={searchTerm}
                onSearchChange={setSearchTerm}
                selectedCategory={selectedCategory}
                onCategoryChange={setSelectedCategory}
                selectedStatus={selectedStatus}
                onStatusChange={setSelectedStatus}
              />

              <ComplaintList
                complaints={filteredComplaints}
                loading={loading}
                error={apiError}
                onRefresh={loadComplaints}
                onStatusUpdate={handleStatusUpdate}
                onDelete={handleDeleteComplaint}
              />
            </div>
          </div>
        </div>
      </main>

      <footer className="footer">
        <div className="footer-inner">
          <div>
            <strong>GramSeva Rural Development Portal</strong> - Empowering villages with transparency.
          </div>
          <div>MERN Stack Full Stack Development Project</div>
        </div>
      </footer>
    </div>
  );
}
