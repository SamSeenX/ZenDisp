/**
 * Static Page & Collection Generator for ZenDisp
 */
import fs from 'fs';
import { resolve, dirname } from 'path';
import { fileURLToPath } from 'url';
import { SITE_URL, SITE_NAME } from './site-config.js';
import { parseFrontmatter, renderMarkdown, calculateReadingMetrics } from './markdown-parser.js';
import {
  getHeaderHtml,
  getFooterHtml,
  getSeoMetaHtml,
  getArticleSchema,
  getBreadcrumbSchema,
  renderSchemaTag
} from '../src/core/layout-template.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT_DIR = resolve(__dirname, '..');
const CONTENT_DIR = resolve(ROOT_DIR, 'content', 'items');
const ITEMS_DIR = resolve(ROOT_DIR, 'items');

function loadItems() {
  if (!fs.existsSync(CONTENT_DIR)) return [];
  const files = fs.readdirSync(CONTENT_DIR).filter(f => f.endsWith('.md'));
  return files.map(file => {
    const raw = fs.readFileSync(resolve(CONTENT_DIR, file), 'utf8');
    const { data, content } = parseFrontmatter(raw);
    const bodyHtml = renderMarkdown(content);
    const metrics = calculateReadingMetrics(content);
    return { ...data, bodyHtml, ...metrics };
  });
}

function generateItemPage(item) {
  const canonicalPath = `/items/${item.id}/`;
  const seoMetaHtml = getSeoMetaHtml({
    title: `${item.title} | ${SITE_NAME}`,
    description: item.description,
    path: canonicalPath,
    image: `${SITE_URL}/og/${item.id}.svg`,
    type: 'article'
  });
  const articleSchema = getArticleSchema({
    title: item.title,
    description: item.description,
    publishedDate: item.publishedDate,
    path: canonicalPath,
    wordCount: item.wordCount,
    readingTimeMinutes: item.readingTimeMinutes
  });
  const breadcrumbsSchema = getBreadcrumbSchema([
    { name: 'Home', url: '/' },
    { name: 'Documentation', url: '/items/' },
    { name: item.title, url: canonicalPath }
  ]);

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${item.title} | ${SITE_NAME}</title>
  <meta name="description" content="${item.description}">
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">
  <link rel="stylesheet" href="/src/styles/main.css">
${seoMetaHtml}
  ${renderSchemaTag(articleSchema)}
  ${renderSchemaTag(breadcrumbsSchema)}
</head>
<body>
  ${getHeaderHtml(canonicalPath)}
  <main class="container">
    <article class="page-header">
      <div style="display: flex; gap: 0.75rem; align-items: center; margin-bottom: 0.5rem;">
        <span class="badge" style="color: var(--accent); font-weight: 600; text-transform: uppercase; font-size: 0.85rem;">${item.category}</span>
        <span style="color: var(--text-secondary); font-size: 0.85rem;">•</span>
        <span style="color: var(--text-secondary); font-size: 0.85rem;">${item.readingTimeLabel}</span>
      </div>
      <h1>${item.title}</h1>
      <p style="color: var(--text-secondary);">${item.tagline}</p>
    </article>
    <div class="prose">
      ${item.bodyHtml}
      <p style="margin-top: 2rem;"><a href="/items/" class="btn btn-secondary">&larr; Back to Documentation</a></p>
    </div>
  </main>
  ${getFooterHtml()}
  <script type="module" src="/src/main.js"></script>
</body>
</html>`;
}

function generateArchivePage(items) {
  const currentPath = '/items/';
  const seoMetaHtml = getSeoMetaHtml({
    title: `Documentation & Guides | ${SITE_NAME}`,
    description: 'Learn how to configure macOS virtual displays, custom aspect ratios, and HiDPI density scaling.',
    path: currentPath,
    type: 'website'
  });
  const breadcrumbsSchema = getBreadcrumbSchema([
    { name: 'Home', url: '/' },
    { name: 'Documentation', url: currentPath }
  ]);

  const cardsHtml = items.map(item => `      <div class="card">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem;">
          <span class="badge" style="color: var(--accent); font-weight: 600; font-size: 0.8rem;">${item.category}</span>
          <span style="color: var(--text-secondary); font-size: 0.75rem;">${item.readingTimeLabel}</span>
        </div>
        <h3><a href="/items/${item.id}/">${item.title}</a></h3>
        <p>${item.tagline}</p>
        <a href="/items/${item.id}/" class="btn btn-secondary" style="margin-top: 1rem; display: inline-block;">Read Guide &rarr;</a>
      </div>`).join('\n');

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Documentation & Guides | ${SITE_NAME}</title>
  <meta name="description" content="Explore ZenDisp technical guides for macOS virtual displays, HiDPI scaling, and PiP stream overlays.">
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">
  <link rel="stylesheet" href="/src/styles/main.css">
${seoMetaHtml}
  ${renderSchemaTag(breadcrumbsSchema)}
</head>
<body>
  ${getHeaderHtml(currentPath)}
  <main class="container">
    <header class="page-header">
      <h1>ZenDisp Documentation</h1>
      <p style="color: var(--text-secondary);">Native macOS virtual display guides, HiDPI scaling architecture, and keyboard shortcuts.</p>
    </header>
    <div class="features-grid">
${cardsHtml}
    </div>
  </main>
  ${getFooterHtml()}
  <script type="module" src="/src/main.js"></script>
</body>
</html>`;
}

export function generatePages() {
  if (!fs.existsSync(ITEMS_DIR)) fs.mkdirSync(ITEMS_DIR, { recursive: true });
  const items = loadItems();
  items.forEach(item => {
    const html = generateItemPage(item);
    const itemDir = resolve(ITEMS_DIR, item.id);
    if (!fs.existsSync(itemDir)) fs.mkdirSync(itemDir, { recursive: true });
    fs.writeFileSync(resolve(itemDir, 'index.html'), html, 'utf8');
    fs.writeFileSync(resolve(ITEMS_DIR, `${item.id}.html`), html, 'utf8');
  });
  fs.writeFileSync(resolve(ITEMS_DIR, 'index.html'), generateArchivePage(items), 'utf8');
  console.log(`[Pages Generator] Compiled ${items.length} markdown items for ${SITE_NAME}.`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  generatePages();
}
