/**
 * Header Sub-Template
 * Renders the top landmark container, brand logo, navigation links, and theme toggle.
 */

import { getNavHtml } from './nav.js';

export function getHeaderHtml(currentPath = '/') {
  const navHtml = getNavHtml(currentPath);

  return `<header class="site-header">
  <div class="header-container">
    <a href="/" class="brand-logo" aria-label="ZenDisp Home">
      <span class="logo-icon">🖥️</span>
      <span class="logo-text">ZenDisp</span>
    </a>
    ${navHtml}
    <div class="header-actions">
      <a href="https://github.com/SamSeenX/ZenDisp/releases/latest/download/ZenDisp.dmg" class="header-download-btn" aria-label="Download ZenDisp DMG">
        <span>Download DMG</span>
      </a>
      <button id="theme-toggle-btn" class="theme-toggle" aria-label="Toggle theme">🌙</button>
      <button id="mobile-menu-btn" class="mobile-menu-btn" aria-label="Toggle navigation menu" aria-expanded="false">
        <span class="hamburger-line"></span>
        <span class="hamburger-line"></span>
        <span class="hamburger-line"></span>
      </button>
    </div>
  </div>
</header>`;
}
