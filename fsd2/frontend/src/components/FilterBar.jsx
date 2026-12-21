import React from 'react';

const CATEGORIES = ['All', 'Water', 'Roads', 'Electricity', 'Sanitation'];
const STATUSES = ['All', 'Pending', 'In Progress', 'Resolved'];

export default function FilterBar({
  searchTerm,
  onSearchChange,
  selectedCategory,
  onCategoryChange,
  selectedStatus,
  onStatusChange,
}) {
  return (
    <div className="filter-bar">
      <div className="search-input-wrapper">
        <input
          type="text"
          className="form-input"
          placeholder="🔍 Search citizen, village, description..."
          value={searchTerm}
          onChange={(e) => onSearchChange(e.target.value)}
        />
      </div>

      <div className="filter-selects">
        <select
          className="filter-select"
          value={selectedCategory}
          onChange={(e) => onCategoryChange(e.target.value)}
        >
          {CATEGORIES.map((cat) => (
            <option key={cat} value={cat}>
              {cat === 'All' ? '📁 All Categories' : cat}
            </option>
          ))}
        </select>

        <select
          className="filter-select"
          value={selectedStatus}
          onChange={(e) => onStatusChange(e.target.value)}
        >
          {STATUSES.map((stat) => (
            <option key={stat} value={stat}>
              {stat === 'All' ? '⚡ All Statuses' : stat}
            </option>
          ))}
        </select>
      </div>
    </div>
  );
}
