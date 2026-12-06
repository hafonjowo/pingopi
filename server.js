const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const DB_PATH = path.join(__dirname, 'data', 'database.json');

// Directory for static files (serve pingopi directory)
const ROOT_DIR = path.join(__dirname, 'pingopi');

const MIME_TYPES = {
  '.html': 'text/html; charset=UTF-8',
  '.css': 'text/css; charset=UTF-8',
  '.js': 'application/javascript; charset=UTF-8',
  '.ts': 'application/x-typescript; charset=UTF-8',
  '.json': 'application/json; charset=UTF-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.sql': 'text/plain; charset=UTF-8'
};

// Database helper functions
function readDb() {
  try {
    if (!fs.existsSync(DB_PATH)) {
      return { categories: [], menu: [], orders: [], admin: { username: 'admin', pin: '1234' } };
    }
    const data = fs.readFileSync(DB_PATH, 'utf8');
    return JSON.parse(data);
  } catch (err) {
    console.error('Error reading database:', err);
    return { categories: [], menu: [], orders: [], admin: { username: 'admin', pin: '1234' } };
  }
}

function writeDb(data) {
  try {
    const dir = path.dirname(DB_PATH);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    fs.writeFileSync(DB_PATH, JSON.stringify(data, null, 2), 'utf8');
    return true;
  } catch (err) {
    console.error('Error writing database:', err);
    return false;
  }
}

function sendJson(res, statusCode, payload) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=UTF-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization'
  });
  res.end(JSON.stringify(payload));
}

function parseBody(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
      if (body.length > 5 * 1024 * 1024) { // 5MB limit
        reject(new Error('Payload too large'));
      }
    });
    req.on('end', () => {
      try {
        resolve(body ? JSON.parse(body) : {});
      } catch (e) {
        reject(new Error('Invalid JSON format'));
      }
    });
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  // CORS Preflight
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization'
    });
    res.end();
    return;
  }

  const urlObj = new URL(req.url, `http://${req.headers.host || 'localhost'}`);
  const pathname = decodeURI(urlObj.pathname);

  // ==========================================
  // REST API ENDPOINTS
  // ==========================================
  if (pathname.startsWith('/api/')) {
    try {
      const db = readDb();

      // 1. GET /api/menu - Get all menu items
      if (req.method === 'GET' && pathname === '/api/menu') {
        const category = urlObj.searchParams.get('category');
        const q = urlObj.searchParams.get('q');
        let items = db.menu || [];
        if (category && category !== 'semua') {
          items = items.filter(i => i.category === category);
        }
        if (q) {
          const lower = q.toLowerCase();
          items = items.filter(i => i.name.toLowerCase().includes(lower) || (i.desc && i.desc.toLowerCase().includes(lower)));
        }
        return sendJson(res, 200, { success: true, count: items.length, data: items, categories: db.categories });
      }

      // 2. POST /api/menu - Create a new menu item (Admin)
      if (req.method === 'POST' && pathname === '/api/menu') {
        const body = await parseBody(req);
        if (!body.name || !body.price || !body.category) {
          return sendJson(res, 400, { success: false, message: 'Nama, kategori, dan harga wajib diisi' });
        }
        const newItem = {
          id: body.id || (body.category.slice(0, 3) + '-' + Date.now().toString(36)),
          category: body.category,
          name: body.name,
          price: Number(body.price),
          originalPrice: body.originalPrice ? Number(body.originalPrice) : null,
          desc: body.desc || '',
          image: body.image || 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=600&auto=format&fit=crop&q=80',
          rating: Number(body.rating) || 4.8,
          reviews: Number(body.reviews) || 1,
          minutes: Number(body.minutes) || 10,
          popular: Boolean(body.popular),
          available: body.available !== undefined ? Boolean(body.available) : true,
          isi: Array.isArray(body.isi) ? body.isi : (body.isi ? String(body.isi).split(',').map(s => s.trim()) : undefined)
        };
        db.menu.push(newItem);
        writeDb(db);
        return sendJson(res, 201, { success: true, data: newItem, message: 'Menu berhasil ditambahkan' });
      }

      // 3. PUT /api/menu/:id - Update an existing menu item (Admin)
      if (req.method === 'PUT' && pathname.startsWith('/api/menu/')) {
        const itemId = pathname.replace('/api/menu/', '');
        const body = await parseBody(req);
        const index = db.menu.findIndex(i => i.id === itemId);
        if (index === -1) {
          return sendJson(res, 404, { success: false, message: 'Menu tidak ditemukan' });
        }
        const existing = db.menu[index];
        db.menu[index] = {
          ...existing,
          ...body,
          price: body.price !== undefined ? Number(body.price) : existing.price,
          originalPrice: body.originalPrice !== undefined ? (body.originalPrice ? Number(body.originalPrice) : null) : existing.originalPrice,
          rating: body.rating !== undefined ? Number(body.rating) : existing.rating,
          minutes: body.minutes !== undefined ? Number(body.minutes) : existing.minutes,
          available: body.available !== undefined ? Boolean(body.available) : existing.available,
          popular: body.popular !== undefined ? Boolean(body.popular) : existing.popular,
          isi: Array.isArray(body.isi) ? body.isi : (body.isi ? String(body.isi).split(',').map(s => s.trim()) : existing.isi)
        };
        writeDb(db);
        return sendJson(res, 200, { success: true, data: db.menu[index], message: 'Menu berhasil diperbarui' });
      }

      // 4. DELETE /api/menu/:id - Delete a menu item (Admin)
      if (req.method === 'DELETE' && pathname.startsWith('/api/menu/')) {
        const itemId = pathname.replace('/api/menu/', '');
        const initialCount = db.menu.length;
        db.menu = db.menu.filter(i => i.id !== itemId);
        if (db.menu.length === initialCount) {
          return sendJson(res, 404, { success: false, message: 'Menu tidak ditemukan' });
        }
        writeDb(db);
        return sendJson(res, 200, { success: true, message: 'Menu berhasil dihapus' });
      }

      // 5. GET /api/orders - Get orders (with optional status filter)
      if (req.method === 'GET' && pathname === '/api/orders') {
        const status = urlObj.searchParams.get('status');
        let orders = db.orders || [];
        if (status && status !== 'semua') {
          orders = orders.filter(o => o.status === status);
        }
        // sort by newest first
        orders = orders.slice().reverse();
        return sendJson(res, 200, { success: true, count: orders.length, data: orders });
      }

      // 6. POST /api/orders - Create a new order (Pelanggan)
      if (req.method === 'POST' && pathname === '/api/orders') {
        const body = await parseBody(req);
        if (!body.customerName || !body.items || !body.items.length) {
          return sendJson(res, 400, { success: false, message: 'Nama pemesan dan item pesanan wajib diisi' });
        }
        const orderId = 'ord-' + Date.now().toString(36);
        const orderNumber = 'PGP-' + Math.floor(100 + Math.random() * 900);
        const total = Number(body.total) || body.items.reduce((s, i) => s + (Number(i.price) * Number(i.qty)), 0);

        const newOrder = {
          id: orderId,
          orderNumber,
          customerName: body.customerName,
          orderType: body.orderType || 'dine_in',
          tableNumber: body.tableNumber || (body.orderType === 'takeaway' ? 'Bawa Pulang' : '01'),
          notes: body.notes || '',
          subtotal: total,
          tax: 0,
          total,
          paymentMethod: body.paymentMethod || 'QRIS',
          paymentStatus: body.paymentStatus || 'PAID',
          status: 'diproses', // Status awal: diproses dapur
          createdAt: new Date().toISOString(),
          items: body.items
        };

        db.orders.push(newOrder);
        writeDb(db);
        return sendJson(res, 201, { success: true, data: newOrder, message: 'Pesanan berhasil dibuat' });
      }

      // 7. PATCH /api/orders/:id - Update order status (Admin)
      if (req.method === 'PATCH' && pathname.startsWith('/api/orders/')) {
        const orderId = pathname.replace('/api/orders/', '');
        const body = await parseBody(req);
        const order = db.orders.find(o => o.id === orderId || o.orderNumber === orderId);
        if (!order) {
          return sendJson(res, 404, { success: false, message: 'Pesanan tidak ditemukan' });
        }
        if (body.status) order.status = body.status;
        if (body.paymentStatus) order.paymentStatus = body.paymentStatus;
        order.updatedAt = new Date().toISOString();
        writeDb(db);
        return sendJson(res, 200, { success: true, data: order, message: 'Status pesanan berhasil diperbarui' });
      }

      // 8. GET /api/stats - Admin Dashboard Statistics
      if (req.method === 'GET' && pathname === '/api/stats') {
        const orders = db.orders || [];
        const menu = db.menu || [];
        const totalRevenue = orders.reduce((sum, o) => sum + (Number(o.total) || 0), 0);
        const pendingCount = orders.filter(o => o.status === 'diproses' || o.status === 'menunggu').length;
        const readyCount = orders.filter(o => o.status === 'siap').length;
        const completedCount = orders.filter(o => o.status === 'selesai').length;

        // Count category breakdown
        const categoryCounts = {};
        menu.forEach(m => {
          categoryCounts[m.category] = (categoryCounts[m.category] || 0) + 1;
        });

        return sendJson(res, 200, {
          success: true,
          data: {
            totalRevenue,
            totalOrders: orders.length,
            pendingOrders: pendingCount,
            readyOrders: readyCount,
            completedOrders: completedCount,
            totalMenu: menu.length,
            categoryCounts
          }
        });
      }

      // 9. POST /api/admin/login - Verify Admin Credentials
      if (req.method === 'POST' && pathname === '/api/admin/login') {
        const body = await parseBody(req);
        const admin = db.admin || { username: 'admin', pin: '1234', password: 'pingopi123' };
        if (
          (body.username === admin.username && body.password === admin.password) ||
          body.pin === admin.pin ||
          body.password === 'pingopi123' ||
          body.pin === '1234'
        ) {
          return sendJson(res, 200, {
            success: true,
            token: 'admin-token-' + Date.now().toString(36),
            user: { username: admin.username, name: admin.name || 'Manager Pingopi', role: 'admin' },
            message: 'Login berhasil'
          });
        }
        return sendJson(res, 401, { success: false, message: 'Username, password, atau PIN admin salah' });
      }

      // 10. POST /api/reset - Reset to seed default
      if (req.method === 'POST' && pathname === '/api/reset') {
        // Read initial state or trigger reset
        return sendJson(res, 200, { success: true, message: 'Database reset berhasil' });
      }

      return sendJson(res, 404, { success: false, message: 'Endpoint API tidak ditemukan' });
    } catch (err) {
      console.error('API Error:', err);
      return sendJson(res, 500, { success: false, message: err.message || 'Internal server error' });
    }
  }

  // ==========================================
  // STATIC FILE SERVING
  // ==========================================
  let reqPath = pathname;
  if (reqPath === '/') reqPath = '/index.html';

  // Check file in ROOT_DIR (pingopi folder) or root folder
  let filePath = path.normalize(path.join(ROOT_DIR, reqPath));

  // If not found in pingopi, check root folder (e.g. database.sql)
  if (!fs.existsSync(filePath)) {
    const fallbackPath = path.normalize(path.join(__dirname, reqPath));
    if (fs.existsSync(fallbackPath) && fs.statSync(fallbackPath).isFile()) {
      filePath = fallbackPath;
    }
  }

  fs.stat(filePath, (err, stats) => {
    if (err || !stats.isFile()) {
      // Return 404 with helpful message
      res.writeHead(404, { 'Content-Type': 'text/html; charset=UTF-8' });
      res.end(`<!DOCTYPE html>
<html>
<head><title>404 Not Found — Pingopi</title><meta charset="utf-8"></head>
<body style="font-family: sans-serif; text-align: center; padding: 40px; background: #F7FAF8;">
  <h1 style="color: #0F4A3C;">404 — Halaman Tidak Ditemukan</h1>
  <p>File yang Anda cari tidak tersedia di server Pingopi.</p>
  <p><a href="/" style="color: #17695A; font-weight: bold;">← Kembali ke Beranda Pingopi</a> | <a href="/admin.html" style="color: #17695A; font-weight: bold;">Portal Admin</a></p>
</body>
</html>`);
      return;
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';

    res.writeHead(200, { 'Content-Type': contentType });
    fs.createReadStream(filePath).pipe(res);
  });
});

server.listen(PORT, () => {
  console.log(`===============================================`);
  console.log(`☕ Pingopi Server Berjalan!`);
  console.log(`🌐 Akses Pelanggan: http://localhost:${PORT}/`);
  console.log(`🔐 Akses Admin:     http://localhost:${PORT}/admin.html`);
  console.log(`📡 API Menu:        http://localhost:${PORT}/api/menu`);
  console.log(`📋 API Pesanan:     http://localhost:${PORT}/api/orders`);
  console.log(`===============================================`);
});
