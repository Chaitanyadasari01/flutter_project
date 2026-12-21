import React from 'react';

export default function Header({ isOnline = true }) {
  return (
    <header className="header">
      <div className="header-inner">
        <div className="brand-section">
          <div className="brand-icon">
            <svg
              width="26"
              height="26"
              viewBox="0 0 24 24"
              fill="none"
              stroke="#ffffff"
              strokeWidth="2.2"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
              <polyline points="9 22 9 12 15 12 15 22"></polyline>
            </svg>
          </div>
          <div>
            <h1 className="brand-title">
              GramSeva
              <span className="brand-badge">Rural Portal</span>
            </h1>
            <p className="brand-subtitle">
              Citizen Grievance Redressal & Infrastructure Management
            </p>
          </div>
        </div>

        <div className="header-status">
          <span
            className="status-dot"
            style={{
              backgroundColor: isOnline ? '#34d399' : '#f87171',
              boxShadow: isOnline ? '0 0 8px #34d399' : '0 0 8px #f87171',
            }}
          />
          <span>{isOnline ? 'System Online (API Connected)' : 'Offline / Checking API'}</span>
        </div>
      </div>
    </header>
  );
}
