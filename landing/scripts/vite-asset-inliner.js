/**
 * Smart Asset Inliner Plugin for Vite
 * Automatically inlines critical CSS and JS into generated HTML files to optimize Core Web Vitals.
 */
import fs from 'fs';
import { resolve } from 'path';

export function smartAssetInlinerPlugin(isProd, rootDir) {
  const CSS_INLINE_LIMIT = 20 * 1024;
  const JS_INLINE_LIMIT = 5 * 1024;

  return {
    name: 'smart-asset-inliner-plugin',
    enforce: 'post',
    apply: 'build',
    closeBundle() {
      if (!isProd) return;
      const distDir = resolve(rootDir, 'dist');
      if (!fs.existsSync(distDir)) return;

      const assetsDir = resolve(distDir, 'assets');
      if (!fs.existsSync(assetsDir)) return;

      const cssFiles = fs.readdirSync(assetsDir).filter(f => f.endsWith('.css'));
      const cssFileName = cssFiles[0] || '';
      let cssContent = '';
      let cssSize = 0;
      if (cssFileName) {
        cssContent = fs.readFileSync(resolve(assetsDir, cssFileName), 'utf8');
        cssSize = Buffer.byteLength(cssContent, 'utf8');
      }

      const jsFiles = fs.readdirSync(assetsDir).filter(f => f.startsWith('main-') && f.endsWith('.js'));
      const jsFileName = jsFiles[0] || '';
      let jsContent = '';
      let jsSize = 0;
      if (jsFileName) {
        jsContent = fs.readFileSync(resolve(assetsDir, jsFileName), 'utf8');
        jsSize = Buffer.byteLength(jsContent, 'utf8');
      }

      const htmlFiles = [];
      function collectHtml(dir) {
        fs.readdirSync(dir, { withFileTypes: true }).forEach(entry => {
          const res = resolve(dir, entry.name);
          if (entry.isDirectory() && entry.name !== 'assets') {
            collectHtml(res);
          } else if (entry.isFile() && entry.name.endsWith('.html')) {
            htmlFiles.push(res);
          }
        });
      }
      collectHtml(distDir);

      const linkRegex = cssFileName ? new RegExp(`<link[^>]+href="[/]?[^"]*${cssFileName}"[^>]*>`, 'gi') : null;
      const jsRegex = /<script\s+type="module"\s+crossorigin\s+src="(\/assets\/[^"]+\.js)"><\/script>/gi;

      htmlFiles.forEach(file => {
        let content = fs.readFileSync(file, 'utf8');
        if (linkRegex) {
          if (cssSize <= CSS_INLINE_LIMIT) {
            content = content.replace(linkRegex, `<style>${cssContent}</style>`);
          } else {
            content = content.replace(linkRegex, `<link rel="preload" href="/assets/${cssFileName}" as="style"><link rel="stylesheet" href="/assets/${cssFileName}">`);
          }
        }

        if (jsSize > 0 && jsSize <= JS_INLINE_LIMIT) {
          content = content.replace(jsRegex, '');
          content = content.replace('</body>', `<script type="module">${jsContent}</script></body>`);
        } else {
          const jsMatch = content.match(jsRegex);
          if (jsMatch && jsMatch.length > 0) {
            content = content.replace(jsRegex, '');
            content = content.replace('</body>', `${jsMatch.join('')}</body>`);
          }
        }
        fs.writeFileSync(file, content, 'utf8');
      });

      console.log(`[Smart Asset Inliner] Processed ${htmlFiles.length} HTML files.`);
    }
  };
}
