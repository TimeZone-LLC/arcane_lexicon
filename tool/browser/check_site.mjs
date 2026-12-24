// Opens every page of a built site on a phone, a tablet and a desktop.
// node check_site.mjs <build folder> [base path]
import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import { extname, join } from 'node:path';
import { chromium } from 'playwright';

const [folder, base = ''] = process.argv.slice(2);
if (!folder) {
    console.error('Usage: node check_site.mjs <build folder> [base path]');
    process.exit(64);
}
const types = {
    '.css': 'text/css',
    '.html': 'text/html; charset=utf-8',
    '.js': 'text/javascript',
    '.json': 'application/json',
    '.svg': 'image/svg+xml',
    '.woff2': 'font/woff2',
};

async function answer(address) {
    if (!address.startsWith(base)) return null;
    let path = join(folder, address.slice(base.length));
    if ((await stat(path).catch(() => null))?.isDirectory()) path = join(path, 'index.html');
    const body = await readFile(path).catch(() => null);
    return body && { body, type: types[extname(path)] ?? 'application/octet-stream' };
}

const server = createServer(async (request, response) => {
    const found = await answer(decodeURIComponent(new URL(request.url, 'http://host').pathname));
    response.writeHead(found ? 200 : 404, { 'content-type': found?.type ?? 'text/plain' });
    response.end(found?.body);
});
await new Promise((ready) => server.listen(0, '127.0.0.1', ready));
const origin = `http://127.0.0.1:${server.address().port}`;

const index = JSON.parse(await readFile(join(folder, 'search-index.json'), 'utf8'));
const routes = index.entries.map((entry) => entry.path);
const problems = [];
const browser = await chromium.launch();
for (const [width, height] of [[390, 844], [820, 1180], [1440, 900]]) {
    const page = await browser.newPage({ viewport: { width, height } });
    let place = '';
    const report = (text) => problems.push(`${place}: ${text}`);
    page.on('console', (message) => message.type() === 'error' && report(message.text()));
    page.on('pageerror', (error) => report(error.message));
    page.on('response', (response) => {
        if (response.status() >= 400 && response.url().startsWith(origin)) {
            report(`${response.status()} ${new URL(response.url()).pathname}`);
        }
    });
    for (const route of routes) {
        place = `${route} at ${width}`;
        await page.goto(`${origin}${base}${route}`, { waitUntil: 'networkidle' });
        const found = await page.evaluate(() => {
            const ids = [...document.querySelectorAll('[id]')].map((element) => element.id);
            return {
                overflow: document.documentElement.scrollWidth - innerWidth,
                titles: document.querySelectorAll('h1').length,
                repeated: ids.filter((id, at) => ids.indexOf(id) !== at),
                links: [...document.querySelectorAll('a[href]')]
                    .filter((link) => link.origin === location.origin)
                    .map((link) => link.pathname),
            };
        });
        if (found.overflow > 0) report(`${found.overflow}px wider than the window`);
        if (found.titles !== 1) report(`${found.titles} first level headings`);
        if (found.repeated.length) report(`repeated ids ${found.repeated.join(', ')}`);
        for (const link of new Set(found.links)) {
            if (!(await answer(decodeURIComponent(link)))) report(`dead link ${link}`);
        }
    }
    await page.close();
}
await browser.close();
server.close();
for (const problem of new Set(problems)) console.error(problem);
console.log(`${routes.length} pages, ${new Set(problems).size} problems`);
process.exit(problems.length ? 1 : 0);
