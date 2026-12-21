import React from 'react';

const CATEGORY_STYLES = {
  Water: { class: 'badge-water', icon: '💧' },
  Roads: { class: 'badge-roads', icon: '🛣️' },
  Electricity: { class: 'badge-electricity', icon: '⚡' },
  Sanitation: { class: 'badge-sanitation', icon: '🧹' },
};

const STATUS_CLASSES = {
  Pending: 'status-pending',
  'In Progress': 'status-in-progress',
  Resolved: 'status-resolved',
};

export default function ComplaintCard({ complaint, onStatusUpdate, onDelete }) {
  const { _id, name, village, category, description, status, createdAt } = complaint;

  const categoryStyle = CATEGORY_STYLES[category] || { class: 'badge-water', icon: '📋' };
  const statusClass = STATUS_CLASSES[status] || 'status-pending';

  const formattedDate = new Date(createdAt).toLocaleDateString('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });

  const getInitials = (n) => {
    if (!n) return 'C';
    const parts = n.trim().split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return n.slice(0, 2).toUpperCase();
  };

  return (
    <div className="complaint-card">
      <div className="card-top">
        <div className="citizen-info">
          <div className="citizen-avatar">{getInitials(name)}</div>
          <div className="citizen-meta">
            <h4>{name}</h4>
            <p>
              📍 {village}
            </p>
          </div>
        </div>

        <div className="badge-group">
          <span className={`badge ${categoryStyle.class}`}>
            <span>{categoryStyle.icon}</span>
            <span>{category}</span>
          </span>
          <span className={`badge ${statusClass}`}>
            ● {status}
          </span>
        </div>
      </div>

      <p className="complaint-description">{description}</p>

      <div className="card-footer">
        <div className="complaint-time">
          🕒 Reported on {formattedDate}
        </div>

        <div className="card-actions">
          <select
            className="status-changer"
            value={status}
            onChange={(e) => onStatusUpdate(_id, e.target.value)}
            title="Update grievance status"
          >
            <option value="Pending">Pending</option>
            <option value="In Progress">In Progress</option>
            <option value="Resolved">Resolved</option>
          </select>

          <button
            type="button"
            className="btn-icon-danger"
            onClick={() => {
              if (window.confirm(`Delete complaint by ${name}?`)) {
                onDelete(_id);
              }
            }}
            title="Delete complaint"
          >
            <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <polyline points="3 6 5 6 21 6"></polyline>
              <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
            </svg>
          </button>
        </div>
      </div>
    </div>
  );
}
