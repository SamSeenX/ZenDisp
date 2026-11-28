/**
 * Dynamic OpenGraph Card Generator for ZenDisp Articles
 */
import fs from 'fs';
import { resolve, dirname } from 'path';
import { fileURLToPath } from 'url';
import { parseFrontmatter } from './markdown-parser.js';
import { SITE_NAME } from './site-config.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT_DIR = resolve(__dirname, '..');
const CONTENT_DIR = resolve(ROOT_DIR, 'content', 'items');
const OG_DIR = resolve(ROOT_DIR, 'public', 'og');

function escapeXml(unsafe) {
  return (unsafe || '').replace(/[<>&'"]/g, (c) => {
    switch (c) {
      case '<': return '&lt;';
      case '>': return '&gt;';
      case '&': return '&amp;';
      case '\'': return '&apos;';
      case '"': return '&quot;';
    }
  });
}

function generateSvgCard({ title, category, tagline }) {
  const safeTitle = escapeXml(title);
  const safeCategory = escapeXml((category || 'Architecture').toUpperCase());
  const safeTagline = escapeXml(tagline || '');

  return `<svg width="1200" height="630" viewBox="0 0 1200 630" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#080b10"/>
      <stop offset="100%" stop-color="#0e131a"/>
    </linearGradient>
  </defs>

  <rect width="1200" height="630" fill="url(#bg)"/>
  <rect x="40" y="40" width="1120" height="550" rx="16" fill="none" stroke="#1c232e" stroke-width="2"/>
  <rect x="48" y="48" width="1104" height="534" rx="12" fill="none" stroke="#22c55e" stroke-width="1" stroke-opacity="0.2"/>

  <rect x="80" y="85" width="240" height="40" rx="6" fill="#f97316" fill-opacity="0.12" stroke="#f97316" stroke-width="1" stroke-opacity="0.4"/>
  <text x="200" y="111" fill="#f97316" font-family="ui-monospace, monospace" font-size="15" font-weight="700" text-anchor="middle" letter-spacing="1.5">
    ${safeCategory}
  </text>

  <text x="80" y="240" fill="#f8fafc" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="48" font-weight="800" letter-spacing="-0.03em">
    <tspan x="80" dy="0">${safeTitle}</tspan>
  </text>

  <text x="80" y="340" fill="#94a3b8" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="24" font-weight="400">
    <tspan x="80" dy="0">${safeTagline}</tspan>
  </text>

  <line x1="80" y1="470" x2="1120" y2="470" stroke="#1c232e" stroke-width="1"/>
  <text x="80" y="525" fill="#22c55e" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="28" font-weight="800">🖥️ ${SITE_NAME}</text>
  <text x="1120" y="525" fill="#64748b" font-family="ui-monospace, monospace" font-size="18" font-weight="600" text-anchor="end" letter-spacing="0.05em">NATIVE MACOS UTILITY</text>
</svg>`;
}

export function generateOgCards() {
  if (!fs.existsSync(OG_DIR)) {
    fs.mkdirSync(OG_DIR, { recursive: true });
  }

  if (!fs.existsSync(CONTENT_DIR)) return;

  const files = fs.readdirSync(CONTENT_DIR).filter(f => f.endsWith('.md'));
  let count = 0;

  files.forEach(file => {
    const raw = fs.readFileSync(resolve(CONTENT_DIR, file), 'utf8');
    const { data } = parseFrontmatter(raw);
    if (!data.id || !data.title) return;

    const svg = generateSvgCard(data);
    fs.writeFileSync(resolve(OG_DIR, `${data.id}.svg`), svg, 'utf8');
    count++;
  });

  console.log(`[OG Card Generator] Created ${count} vector social cards in public/og/.`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  generateOgCards();
}
