// A loopback Open Graph stub: one page with metadata and image, one without, a direct image and a 404.
const fs = require('node:fs');
const http = require('node:http');
const path = require('node:path');
const png = fs.readFileSync(path.join(__dirname, 'og-image.png'));
let base = '';
let requests = 0;
const server = http.createServer((req, res) => {
  const send = (status, type, body) => {
    res.writeHead(status, { 'Content-Type': type });
    res.end(body);
  };
  if (req.url === '/counts') return send(200, 'application/json', JSON.stringify({ requests }));
  requests++;
  if (req.url === '/page') {
    return send(200, 'text/html', `<!doctype html><html><head>
      <title>Plain title</title>
      <meta property="og:title" content="Larchcast Stub &amp; Friends">
      <meta property="og:description" content="A local preview">
      <meta property="og:image" content="${base}/og-image.png">
    </head><body></body></html>`);
  }
  if (req.url === '/page-no-image') {
    return send(200, 'text/html', '<meta property="og:title" content="No Picture"><meta name="description" content="Just words">');
  }
  if (req.url === '/og-image.png' || req.url === '/direct.png') {
    return send(200, 'image/png', png);
  }
  if (req.url === '/missing') return send(404, 'text/html', '<meta property="og:title" content="Gone">');
  send(404, 'text/html', 'Not found');
});
server.on('error', error => { console.error(error.code); process.exit(1); });
server.listen(0, '127.0.0.1', () => {
  const port = server.address().port;
  base = `http://127.0.0.1:${port}`;
  console.log(`ready ${port}`);
});
process.stdin.on('end', () => process.exit(0));
process.stdin.resume();
