const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');
const sharp = require(path.join(__dirname, '../landing/node_modules/sharp'));

const svgContent = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="256" height="256">
  <defs>
    <!-- Luminous, clean squircle background -->
    <linearGradient id="squircleBg" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#ffffff" />
      <stop offset="60%" stop-color="#f8fafc" />
      <stop offset="100%" stop-color="#e2e8f0" />
    </linearGradient>

    <!-- Monitor frame gradient -->
    <linearGradient id="monitorFrame" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#1e293b" />
      <stop offset="100%" stop-color="#0f172a" />
    </linearGradient>

    <!-- Glass screen gradient -->
    <linearGradient id="screenGlass" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#0f172a" />
      <stop offset="100%" stop-color="#1e293b" />
    </linearGradient>

    <!-- Aluminum stand gradient -->
    <linearGradient id="standGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#cbd5e1" />
      <stop offset="100%" stop-color="#94a3b8" />
    </linearGradient>

    <!-- Serene Cyan Accent -->
    <linearGradient id="cyanAccent" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#38bdf8" />
      <stop offset="100%" stop-color="#0284c7" />
    </linearGradient>

    <!-- Subtle canvas drop shadow -->
    <filter id="canvasShadow" x="-10%" y="-5%" width="120%" height="120%">
      <feDropShadow dx="0" dy="6" stdDeviation="8" flood-color="#0f172a" flood-opacity="0.12" />
      <feDropShadow dx="0" dy="1" stdDeviation="2" flood-color="#0f172a" flood-opacity="0.08" />
    </filter>

    <!-- Display shadow -->
    <filter id="displayShadow" x="-20%" y="-10%" width="140%" height="130%">
      <feDropShadow dx="0" dy="4" stdDeviation="6" flood-color="#0f172a" flood-opacity="0.20" />
    </filter>
  </defs>

  <!-- Squircle Base with Soft Apple Shadow -->
  <rect x="20" y="20" width="216" height="216" rx="50" ry="50" fill="url(#squircleBg)" filter="url(#canvasShadow)" stroke="#e2e8f0" stroke-width="1.5" />

  <!-- Inner subtle border highlight -->
  <rect x="21" y="21" width="214" height="214" rx="49" ry="49" fill="none" stroke="#ffffff" stroke-width="1.5" opacity="0.8" />

  <!-- Studio Display Shadow Group -->
  <g filter="url(#displayShadow)">
    <!-- Stand Neck -->
    <path d="M 116 168 L 140 168 L 144 190 L 112 190 Z" fill="url(#standGrad)" />
    <!-- Stand Foot Base -->
    <rect x="96" y="190" width="64" height="5" rx="2.5" ry="2.5" fill="url(#standGrad)" />
    <rect x="96" y="190" width="64" height="1.5" rx="0.75" ry="0.75" fill="#f1f5f9" opacity="0.8" />

    <!-- Monitor Outer Body -->
    <rect x="42" y="58" width="172" height="114" rx="12" ry="12" fill="url(#monitorFrame)" stroke="#334155" stroke-width="1.5" />
  </g>

  <!-- Screen Bezel & Display Surface -->
  <g transform="translate(42, 58)">
    <!-- Inner Screen Display Area (164 x 106) -->
    <rect x="4" y="4" width="164" height="106" rx="8" ry="8" fill="url(#screenGlass)" />

    <!-- Left Virtual Display Tile (60% split) -->
    <rect x="6" y="6" width="94" height="102" rx="6" ry="6" fill="#38bdf8" fill-opacity="0.10" />
    <!-- Left Tile Header Bar -->
    <rect x="10" y="10" width="40" height="3" rx="1.5" fill="#38bdf8" opacity="0.6" />
    <!-- Left Tile Window Content Lines -->
    <rect x="10" y="18" width="64" height="2" rx="1" fill="#94a3b8" opacity="0.3" />
    <rect x="10" y="24" width="50" height="2" rx="1" fill="#94a3b8" opacity="0.3" />
    <!-- Zen Ensō Minimalist Ring in Left Pane -->
    <circle cx="53" cy="62" r="16" fill="none" stroke="url(#cyanAccent)" stroke-width="3" stroke-linecap="round" stroke-dasharray="80 18" transform="rotate(-30 53 62)" />
    <circle cx="53" cy="62" r="4" fill="#38bdf8" />

    <!-- Right Virtual Display Tile (40% split) -->
    <rect x="106" y="6" width="60" height="102" rx="6" ry="6" fill="#64748b" fill-opacity="0.12" />
    <!-- Right Tile Header Bar -->
    <rect x="110" y="10" width="30" height="3" rx="1.5" fill="#94a3b8" opacity="0.5" />
    <!-- Right Tile Content Preview Blocks -->
    <rect x="110" y="20" width="48" height="28" rx="3" fill="#334155" opacity="0.4" />
    <rect x="110" y="54" width="48" height="20" rx="3" fill="#334155" opacity="0.3" />

    <!-- Interactive Draggable Divider Line -->
    <rect x="101" y="6" width="3" height="102" rx="1.5" fill="url(#cyanAccent)" />
    <!-- Draggable Handle Pill in Divider -->
    <rect x="100" y="50" width="5" height="14" rx="2.5" fill="#ffffff" />
    <rect x="101.5" y="54" width="2" height="6" rx="1" fill="#0284c7" />

    <!-- Subtle Screen Glass Glare -->
    <path d="M 6 6 L 168 6 L 120 40 L 6 40 Z" fill="#ffffff" opacity="0.05" />
  </g>
</svg>`;

const projectDir = path.resolve(__dirname, '..');
const svgPath = path.join(projectDir, 'Resources/AppIcon.svg');
const iconsetDir = path.join(projectDir, 'build/AppIcon.iconset');
const icnsPath = path.join(projectDir, 'Resources/AppIcon.icns');

fs.writeFileSync(svgPath, svgContent, 'utf-8');
console.log('==> Wrote new minimalist SVG to', svgPath);

if (!fs.existsSync(iconsetDir)) {
  fs.mkdirSync(iconsetDir, { recursive: true });
}

const sizes = [
  { name: 'icon_16x16.png', size: 16 },
  { name: 'icon_16x16@2x.png', size: 32 },
  { name: 'icon_32x32.png', size: 32 },
  { name: 'icon_32x32@2x.png', size: 64 },
  { name: 'icon_128x128.png', size: 128 },
  { name: 'icon_128x128@2x.png', size: 256 },
  { name: 'icon_256x256.png', size: 256 },
  { name: 'icon_256x256@2x.png', size: 512 },
  { name: 'icon_512x512.png', size: 512 },
  { name: 'icon_512x512@2x.png', size: 1024 }
];

async function generate() {
  const svgBuffer = Buffer.from(svgContent);
  for (const item of sizes) {
    const outPath = path.join(iconsetDir, item.name);
    await sharp(svgBuffer, { density: 300 })
      .resize(item.size, item.size)
      .png()
      .toFile(outPath);
  }
  console.log('==> Rendered all icon sizes to', iconsetDir);

  execSync(`iconutil -c icns "${iconsetDir}" -o "${icnsPath}"`);
  console.log('==> Successfully compiled AppIcon.icns to', icnsPath);

  // Also update landing/public favicons
  const faviconSvgPath = path.join(projectDir, 'landing/public/favicon.svg');
  fs.copyFileSync(svgPath, faviconSvgPath);
  await sharp(svgBuffer, { density: 300 }).resize(180, 180).png().toFile(path.join(projectDir, 'landing/public/apple-touch-icon.png'));
  console.log('==> Synced landing favicons');
}

generate().catch(err => {
  console.error(err);
  process.exit(1);
});
