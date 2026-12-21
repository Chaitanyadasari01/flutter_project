import React from 'react';
import ComplaintCard from './ComplaintCard';

export default function ComplaintList({
  complaints,
  loading,
  error,
  onRefresh,
  onStatusUpdate,
  onDelete,
}) {
  if (loading) {
    return (
      <div className="state-box">
        <svg className="state-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="12" r="10" strokeDasharray="60" strokeDashoffset="20"></circle>
        </svg>
        <div className="state-title">Loading Grievances...</div>
        <div className="state-desc">Fetching latest data from the GramSeva server.</div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="state-box" style={{ borderColor: '#fca5a5' }}>
        <svg className="state-icon" style={{ color: '#ef4444' }} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="12" r="10"></circle>
          <line x1="12" y1="8" x2="12" y2="12"></line>
          <line x1="12" y1="16" x2="12.01" y2="16"></line>
        </svg>
        <div className="state-title" style={{ color: '#b91c1c' }}>Failed to Load Complaints</div>
        <div className="state-desc" style={{ marginBottom: '1rem' }}>{error}</div>
        <button
          type="button"
          onClick={onRefresh}
          className="btn-primary"
          style={{ width: 'auto', margin: '0 auto', display: 'inline-flex' }}
        >
          🔄 Try Reconnecting
        </button>
      </div>
    );
  }

  if (complaints.length === 0) {
    return (
      <div className="state-box">
        <svg className="state-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">
          <path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"></path>
        </svg>
        <div className="state-title">No Grievances Found</div>
        <div className="state-desc">
          There are no complaints matching your criteria, or no complaints have been registered yet.
        </div>
      </div>
    );
  }

  return (
    <div className="complaints-list">
      {complaints.map((item) => (
        <ComplaintCard
          key={item._id}
          complaint={item}
          onStatusUpdate={onStatusUpdate}
          onDelete={onDelete}
        />
      ))}
    </div>
  );
}
