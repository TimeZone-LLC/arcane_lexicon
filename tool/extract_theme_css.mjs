// Pack a generated Lexicon site for static hosting. Keep the initial theme
// inline for first paint. Alternate themes share cacheable files across pages.
import { createHash } from 'node:crypto';
import { readdir, readFile, writeFile } from 'node:fs/promises';
import { join, resolve } from 'node:path';

const root = resolve(process.argv[2] ?? 'build/jaspr');
const written = new Set();
const styles = /(<style\b[^>]*\bdata-kb-stylesheet-id="[^"]+"[^>]*\bmedia="not all"[^>]*>)([\s\S]*?)<\/style>/g;
for (const entry of await readdir(root, { recursive: true, withFileTypes: true })) {
  if (!entry.isFile() || !entry.name.endsWith('.html')) continue;
  const path = join(entry.parentPath, entry.name);
  const html = await readFile(path, 'utf8');
  if (!html.includes('data-kb-stylesheet-id=')) continue;
  const files = new Map();
  const packed = html.replace(styles, (tag, open, css) => {
    if (css.startsWith('@import url("kb-theme-')) return tag;
    const hash = createHash('sha256').update(css).digest('hex');
    const file = 'kb-theme-' + hash + '.css';
    if (!written.has(file)) files.set(file, css);
    // Lexicon emits a document base pointing at the site root. Keeping the
    // files there also preserves relative url() references inside the CSS.
    return open + '@import url("' + file + '");</style>';
  });
  if (html === packed) continue;
  for (const [file, css] of files) {
    await writeFile(join(root, file), css);
    written.add(file);
  }
  await writeFile(path, packed);
}
console.log('Extracted ' + written.size + ' shared theme stylesheets.');
