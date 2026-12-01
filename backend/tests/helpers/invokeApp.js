const { EventEmitter } = require('events');
const { PassThrough } = require('stream');

function invokeApp(app, { method = 'GET', url = '/', headers = {}, body = undefined }) {
  return new Promise((resolve, reject) => {
    const normalizedHeaders = {};
    for (const [k, v] of Object.entries(headers)) {
      normalizedHeaders[k.toLowerCase()] = v;
    }

    const req = new PassThrough();
    req.method = method.toUpperCase();
    req.url = url;
    req.originalUrl = url;
    req.headers = normalizedHeaders;
    const sock = new PassThrough();
    req.connection = sock;
    req.socket = sock;

    if (body !== undefined) {
      const payload = typeof body === 'string' ? body : JSON.stringify(body);
      if (!normalizedHeaders['content-type']) {
        normalizedHeaders['content-type'] = 'application/json';
      }
      normalizedHeaders['content-length'] = Buffer.byteLength(payload).toString();
      req.end(payload);
    } else {
      req.end();
    }

    const resHeaders = {};
    const chunks = [];
    const res = new EventEmitter();
    res.statusCode = 200;
    res.locals = {};
    res.setHeader = (k, v) => {
      resHeaders[k.toLowerCase()] = v;
    };
    res.getHeader = (k) => resHeaders[k.toLowerCase()];
    res.removeHeader = (k) => {
      delete resHeaders[k.toLowerCase()];
    };
    res.writeHead = (status, hdrs = {}) => {
      res.statusCode = status;
      for (const [k, v] of Object.entries(hdrs)) {
        res.setHeader(k, v);
      }
    };
    res.write = (chunk) => {
      if (chunk) chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
      return true;
    };
    res.end = (chunk) => {
      if (chunk) chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
      const raw = Buffer.concat(chunks).toString('utf8');
      let parsedBody = raw;
      const contentType = res.getHeader('content-type') || '';
      if (contentType.includes('application/json') && raw) {
        try {
          parsedBody = JSON.parse(raw);
        } catch {
          parsedBody = raw;
        }
      }
      resolve({
        status: res.statusCode,
        headers: resHeaders,
        body: parsedBody,
        text: raw,
      });
    };

    app.handle(req, res, (err) => {
      if (err) reject(err);
    });
  });
}

module.exports = { invokeApp };
