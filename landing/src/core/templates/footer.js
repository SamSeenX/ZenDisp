/**
 * Footer Sub-Template
 * Renders the site footer, brand statement, navigation columns, and legal copyright.
 */

export function getFooterHtml() {
  const currentYear = new Date().getFullYear();
  return `<footer class="site-footer">
  <div class="footer-container">
    <div class="footer-brand">
      <div class="footer-logo">🖥️ ZenDisp</div>
      <p class="footer-tagline">High performance native macOS virtual display manager with zero latency streaming.</p>
    </div>
    <nav class="footer-nav" aria-label="Footer Navigation">
      <div class="footer-col">
        <h3>Product</h3>
        <ul><li><a href="/">Overview</a></li><li><a href="/#features">Features</a></li><li><a href="/#shortcuts">Keyboard Shortcuts</a></li><li><a href="https://github.com/SamSeenX/ZenDisp/releases/latest/download/ZenDisp.dmg">Download ZenDisp.dmg</a></li></ul>
      </div>
      <div class="footer-col">
        <h3>Resources</h3>
        <ul><li><a href="/items/">Documentation</a></li><li><a href="/changelog.html">Changelog</a></li><li><a href="/about.html">About & Architecture</a></li><li><a href="https://github.com/SamSeenX/ZenDisp" target="_blank" rel="noopener noreferrer">GitHub Repository ↗</a></li></ul>
      </div>
      <div class="footer-col">
        <h3>Legal</h3>
        <ul><li><a href="/privacy.html">Privacy Policy</a></li><li><a href="/terms.html">Terms of Service</a></li><li><a href="https://github.com/SamSeenX/ZenDisp/issues" target="_blank" rel="noopener noreferrer">Report Issue ↗</a></li></ul>
      </div>
    </nav>
  </div>
  <div class="footer-bottom">
    <p>&copy; ${currentYear} ZenDisp by SamSeen. Released under MIT License for macOS 13.0 and newer.</p>
  </div>
</footer>`;
}
