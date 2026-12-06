-- =======================================================
-- PIN ARCHITECTURE & DATABASE SCHEMA: PINGOPI CAFE
-- Mendukung MySQL, MariaDB, PostgreSQL, dan SQLite
-- Kategori: paketan, makanan, minuman, snack ringan
-- =======================================================

-- 1. TABEL KATEGORI (CATEGORIES)
CREATE TABLE IF NOT EXISTS categories (
    id VARCHAR(32) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    icon VARCHAR(50),
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. TABEL MENU (MENU ITEMS)
CREATE TABLE IF NOT EXISTS menu_items (
    id VARCHAR(32) PRIMARY KEY,
    category_id VARCHAR(32) NOT NULL,
    name VARCHAR(150) NOT NULL,
    slug VARCHAR(150),
    price DECIMAL(12, 2) NOT NULL,
    original_price DECIMAL(12, 2) DEFAULT NULL,
    description TEXT,
    image_url TEXT,
    rating DECIMAL(2, 1) DEFAULT 4.8,
    reviews_count INT DEFAULT 45,
    prep_minutes INT DEFAULT 10,
    is_popular BOOLEAN DEFAULT FALSE,
    is_available BOOLEAN DEFAULT TRUE,
    package_contents TEXT, -- Daftar isi paket untuk kategori 'paket' (JSON format)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- 3. TABEL PENGGUNA ADMIN (ADMIN USERS)
CREATE TABLE IF NOT EXISTS admin_users (
    id VARCHAR(32) PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) DEFAULT 'admin', -- 'admin', 'kasir', 'barista'
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. TABEL PESANAN (ORDERS)
CREATE TABLE IF NOT EXISTS orders (
    id VARCHAR(32) PRIMARY KEY,
    order_number VARCHAR(20) NOT NULL UNIQUE, -- Contoh: PGP-782
    customer_name VARCHAR(100) NOT NULL,
    order_type VARCHAR(20) NOT NULL DEFAULT 'dine_in', -- 'dine_in' atau 'takeaway'
    table_number VARCHAR(20),
    notes TEXT,
    subtotal DECIMAL(12, 2) NOT NULL,
    tax DECIMAL(12, 2) DEFAULT 0,
    total_amount DECIMAL(12, 2) NOT NULL,
    payment_method VARCHAR(20) DEFAULT 'QRIS', -- 'QRIS', 'TUNAI', 'DEBIT'
    payment_status VARCHAR(20) DEFAULT 'PAID', -- 'PENDING', 'PAID', 'REFUNDED'
    order_status VARCHAR(30) DEFAULT 'diproses', -- 'menunggu', 'diproses', 'siap', 'selesai', 'dibatalkan'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. TABEL RINCIAN PESANAN (ORDER ITEMS)
CREATE TABLE IF NOT EXISTS order_items (
    id VARCHAR(32) PRIMARY KEY,
    order_id VARCHAR(32) NOT NULL,
    menu_item_id VARCHAR(32) NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    unit_price DECIMAL(12, 2) NOT NULL,
    quantity INT NOT NULL,
    subtotal DECIMAL(12, 2) NOT NULL,
    customization TEXT, -- Catatan varian (misal: 'Less Sugar, Dingin')
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (menu_item_id) REFERENCES menu_items(id)
);

-- =======================================================
-- SEED DATA: KATEGORI
-- =======================================================
INSERT INTO categories (id, name, slug, description, icon, sort_order) VALUES
('paket', 'Paketan', 'paketan', 'Pilihan paket hemat komplit makan dan minum', '🍱', 1),
('makanan', 'Makanan', 'makanan', 'Menu makanan berat mengenyangkan khas Pingopi', '🍛', 2),
('minuman', 'Minuman', 'minuman', 'Kopi racikan barista, mocktail, dan teh segar', '🥤', 3),
('snack', 'Snack Ringan', 'snack-ringan', 'Camilan renyah teman santai & ngobrol', '🍟', 4);

-- =======================================================
-- SEED DATA: ADMIN USER
-- Default login: username 'admin', password 'pingopi123'
-- =======================================================
INSERT INTO admin_users (id, username, password_hash, full_name, role) VALUES
('adm-01', 'admin', 'e10adc3949ba59abbe56e057f20f883e', 'Manager Pingopi', 'admin'),
('adm-02', 'kasir', 'e10adc3949ba59abbe56e057f20f883e', 'Kasir Pingopi', 'kasir');

-- =======================================================
-- SEED DATA: MENU ITEMS
-- =======================================================

-- 1. PAKETAN
INSERT INTO menu_items (id, category_id, name, slug, price, original_price, description, image_url, rating, reviews_count, prep_minutes, is_popular, is_available, package_contents) VALUES
('pkt-01', 'paket', 'Paket Pagi Pingopi', 'paket-pagi-pingopi', 28000, 35000, 'Kombinasi sarapan favorit: Roti Bakar Cokelat Keju lumer dipadu dengan Kopi Susu Aren Pingopi hangat/dingin.', 'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=600&auto=format&fit=crop&q=80', 4.9, 142, 10, TRUE, TRUE, '["Roti Bakar Cokelat Keju Melted", "Kopi Susu Pingopi Gula Aren"]'),
('pkt-02', 'paket', 'Paket Hemat Ayam Geprek', 'paket-hemat-ayam-geprek', 30000, 36000, 'Nasi hangat pulen dengan ayam crispy pedas gurih sambal bawang, lengkap dengan Es Teh Lemon segar.', 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=600&auto=format&fit=crop&q=80', 4.8, 98, 15, TRUE, TRUE, '["Nasi Ayam Geprek Sambal Korek", "Es Teh Lemon Segar"]'),
('pkt-03', 'paket', 'Paket Nongkrong Berdua', 'paket-nongkrong-berdua', 65000, 78000, 'Paket pas buat nongkrong lama berdua: 2 minuman favorit bebas pilih, 1 porsi kentang goreng renyah, dan 1 porsi pisang goreng keju.', 'https://images.unsplash.com/photo-1541167760496-1628856ab772?w=600&auto=format&fit=crop&q=80', 4.9, 210, 15, TRUE, TRUE, '["2 Minuman Bebas Pilih", "Kentang Goreng Crispy", "Pisang Goreng Keju"]'),
('pkt-04', 'paket', 'Paket Ngopi Santai', 'paket-ngopi-santai', 25000, 32000, 'Pilihan tepat untuk me-time atau kerja: 1 cup Cappuccino dengan latte art lembut ditemani Cireng Rujak crispy gurih.', 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?w=600&auto=format&fit=crop&q=80', 4.7, 85, 8, FALSE, TRUE, '["Cappuccino / Latte Art", "Cireng Rujak Crispy"]'),
('pkt-05', 'paket', 'Paket Sarapan Western', 'paket-sarapan-western', 38000, 46000, 'Butter croissant renyah dari oven dengan scrambled egg lembut serta 1 cup Americano Arabica pilihan.', 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600&auto=format&fit=crop&q=80', 4.8, 64, 12, FALSE, TRUE, '["Butter Croissant Premium", "Americano Arabica Blend", "Scrambled Egg Herb"]');

-- 2. MAKANAN
INSERT INTO menu_items (id, category_id, name, slug, price, original_price, description, image_url, rating, reviews_count, prep_minutes, is_popular, is_available, package_contents) VALUES
('mkn-01', 'makanan', 'Nasi Goreng Spesial Pingopi', 'nasi-goreng-spesial-pingopi', 25000, NULL, 'Nasi goreng bumbu rempah autentik dengan suwiran ayam, sosis sapi, telur mata sapi setengah matang, dan kerupuk udang.', 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=600&auto=format&fit=crop&q=80', 4.9, 188, 15, TRUE, TRUE, NULL),
('mkn-02', 'makanan', 'Nasi Ayam Geprek Sambal Korek', 'nasi-ayam-geprek-sambal-korek', 24000, NULL, 'Ayam fillet crispy berbalut tepung bumbu gurih yang digeprek dengan cabai rawit segar dan minyak bawang wangi.', 'https://images.unsplash.com/photo-1562967914-608f82629710?w=600&auto=format&fit=crop&q=80', 4.8, 145, 12, TRUE, TRUE, NULL),
('mkn-03', 'makanan', 'Spaghetti Carbonara Smoked Beef', 'spaghetti-carbonara-smoked-beef', 28000, 32000, 'Pasta al dente dalam saus krim parmesan yang creamy gurih dengan potongan smoked beef renyah dan lada hitam.', 'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=600&auto=format&fit=crop&q=80', 4.7, 112, 15, FALSE, TRUE, NULL),
('mkn-04', 'makanan', 'Mie Goreng Telur Pingopi', 'mie-goreng-telur-pingopi', 20000, NULL, 'Mie kenyal olahan bumbu manis gurih dengan sayuran segar, bakso sapi, dan telur ceplok.', 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=600&auto=format&fit=crop&q=80', 4.6, 92, 10, FALSE, TRUE, NULL),
('mkn-05', 'makanan', 'Rice Bowl Chicken Teriyaki', 'rice-bowl-chicken-teriyaki', 27000, NULL, 'Potongan ayam empuk berbalut saus teriyaki gurih manis khas Jepang, ditaburi biji wijen di atas nasi hangat.', 'https://images.unsplash.com/photo-1569058242567-93de6f36f8e6?w=600&auto=format&fit=crop&q=80', 4.7, 76, 12, FALSE, TRUE, NULL),
('mkn-06', 'makanan', 'Roti Bakar Cokelat Keju Melted', 'roti-bakar-cokelat-keju-melted', 18000, NULL, 'Roti tawar tebal panggang dengan mentega wangi, selai cokelat hazelnut tebal, dan keju cheddar melimpah.', 'https://images.unsplash.com/photo-1584776296944-ab6fb57b0bdd?w=600&auto=format&fit=crop&q=80', 4.8, 160, 10, TRUE, TRUE, NULL);

-- 3. MINUMAN
INSERT INTO menu_items (id, category_id, name, slug, price, original_price, description, image_url, rating, reviews_count, prep_minutes, is_popular, is_available, package_contents) VALUES
('min-01', 'minuman', 'Kopi Susu Pingopi (Gula Aren)', 'kopi-susu-pingopi-gula-aren', 18000, 22000, 'Signature menu Pingopi! Double shot espresso arabica blend dipadu susu segar creamy dan sirup gula aren murni.', 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=600&auto=format&fit=crop&q=80', 4.9, 320, 5, TRUE, TRUE, NULL),
('min-02', 'minuman', 'Cappuccino Latte Art', 'cappuccino-latte-art', 20000, NULL, 'Keseimbangan sempurna antara espresso pekat, susu steam bertekstur microfoam halus, dihiasi latte art menawan.', 'https://images.unsplash.com/photo-1577968897966-3d4325b36b61?w=600&auto=format&fit=crop&q=80', 4.8, 205, 6, TRUE, TRUE, NULL),
('min-03', 'minuman', 'Blue Mountain Coffee', 'blue-mountain-coffee', 26000, 30000, 'Biji kopi single origin premium dengan aroma floral memikat, keasaman lembut, dan aftertaste manis yang bersih.', 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600&auto=format&fit=crop&q=80', 4.9, 130, 8, TRUE, TRUE, NULL),
('min-04', 'minuman', 'Dalgona Coffee Cream', 'dalgona-coffee-cream', 22000, NULL, 'Kocokan busa kopi karamel kental yang mengambang di atas susu dingin segar berkrim. Sensasi tekstur unik!', 'https://images.unsplash.com/photo-1589396575653-c09c794ff6a6?w=600&auto=format&fit=crop&q=80', 4.7, 95, 6, TRUE, TRUE, NULL),
('min-05', 'minuman', 'Americano Arabica Blend', 'americano-arabica-blend', 15000, NULL, 'Espresso pekat murni yang dilarutkan dengan air mineral dingin atau panas. Bold, tanpa gula, aroma kaya.', 'https://images.unsplash.com/photo-1551030173-122aabc4489c?w=600&auto=format&fit=crop&q=80', 4.6, 88, 4, FALSE, TRUE, NULL),
('min-06', 'minuman', 'Uji Matcha Latte', 'uji-matcha-latte', 23000, NULL, 'Bubuk teh hijau matcha asli Jepang yang dikocok tradisional lalu dituangi steamed milk yang gurih creamy.', 'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?w=600&auto=format&fit=crop&q=80', 4.8, 115, 6, FALSE, TRUE, NULL),
('min-07', 'minuman', 'Signature Dark Chocolate', 'signature-dark-chocolate', 20000, NULL, 'Cokelat hitam pekat premium yang dimasak dengan susu hangat/dingin, rasa pahit-manis mewah bikin nagih.', 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?w=600&auto=format&fit=crop&q=80', 4.7, 98, 6, FALSE, TRUE, NULL),
('min-08', 'minuman', 'Es Teh Lemon Sereh', 'es-teh-lemon-sereh', 10000, NULL, 'Seduhan daun teh hitam pilihan dengan perasan lemon asli dan batang sereh wangi yang menyegarkan dahaga.', 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=600&auto=format&fit=crop&q=80', 4.6, 120, 3, FALSE, TRUE, NULL);

-- 4. SNACK RINGAN
INSERT INTO menu_items (id, category_id, name, slug, price, original_price, description, image_url, rating, reviews_count, prep_minutes, is_popular, is_available, package_contents) VALUES
('snk-01', 'snack', 'Kentang Goreng Crispy Keju', 'kentang-goreng-crispy-keju', 15000, NULL, 'French fries potongan tebal digoreng emas renyah, ditaburi bumbu keju gurih dan disajikan dengan saus mayo.', 'https://images.unsplash.com/photo-1576107232684-1279f3908594?w=600&auto=format&fit=crop&q=80', 4.8, 230, 8, TRUE, TRUE, NULL),
('snk-02', 'snack', 'Dimsum Ayam Udang (4 pcs)', 'dimsum-ayam-udang', 18000, 22000, 'Dimsum kukus lembut dengan isian daging ayam cincang dan udang segar juicy, disajikan bersama saus sambal khas.', 'https://images.unsplash.com/photo-1541696432-82c6da8ce7bf?w=600&auto=format&fit=crop&q=80', 4.9, 175, 10, TRUE, TRUE, NULL),
('snk-03', 'snack', 'Pisang Goreng Keju Karamel', 'pisang-goreng-keju-karamel', 14000, NULL, 'Pisang kepok manis berbalut adonan krispi, disiram susu kental manis, keju parut lembut, dan saus karamel.', 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=600&auto=format&fit=crop&q=80', 4.7, 124, 8, FALSE, TRUE, NULL),
('snk-04', 'snack', 'Cireng Crispy Bumbu Rujak', 'cireng-crispy-bumbu-rujak', 12000, NULL, 'Camilan aci goreng gurih renyah di luar kenyal di dalam, disajikan dengan cocolan saus rujak pedas manis asam segar.', 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=600&auto=format&fit=crop&q=80', 4.7, 95, 8, TRUE, TRUE, NULL),
('snk-05', 'snack', 'Butter Croissant Premium', 'butter-croissant-premium', 17000, NULL, 'Pastry Prancis berlayer renyah keemasan dengan wangi butter lezat. Pas banget dinikmati bareng kopi.', 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=600&auto=format&fit=crop&q=80', 4.8, 86, 5, FALSE, TRUE, NULL),
('snk-06', 'snack', 'Churros Saus Cokelat Belgia', 'churros-saus-cokelat-belgia', 16000, NULL, 'Churros renyah bertabur bubuk gula kayu manis harum, disajikan dengan saus celup cokelat lumer premium.', 'https://images.unsplash.com/photo-1624300629298-e9de39c13be5?w=600&auto=format&fit=crop&q=80', 4.8, 102, 8, FALSE, TRUE, NULL);

-- =======================================================
-- CONTOH DATA PESANAN MASUK (INITIAL SAMPLE ORDERS)
-- =======================================================
INSERT INTO orders (id, order_number, customer_name, order_type, table_number, notes, subtotal, tax, total_amount, payment_method, payment_status, order_status, created_at) VALUES
('ord-01', 'PGP-101', 'Budi Santoso', 'dine_in', '04', 'Kopi es batu sedikit, pisang jangan terlalu manis', 42000, 0, 42000, 'QRIS', 'PAID', 'diproses', CURRENT_TIMESTAMP),
('ord-02', 'PGP-102', 'Siti Rahma', 'dine_in', '07', 'Nasi goreng pedas level 2', 45000, 0, 45000, 'QRIS', 'PAID', 'siap', CURRENT_TIMESTAMP),
('ord-03', 'PGP-103', 'Andi Pratama', 'takeaway', 'Takeaway', 'Tolong sedotan kertas', 28000, 0, 28000, 'QRIS', 'PAID', 'selesai', CURRENT_TIMESTAMP);

INSERT INTO order_items (id, order_id, menu_item_id, item_name, unit_price, quantity, subtotal, customization) VALUES
('oit-01', 'ord-01', 'min-01', 'Kopi Susu Pingopi (Gula Aren)', 18000, 1, 18000, 'Less Ice, Normal Sugar'),
('oit-02', 'ord-01', 'snk-03', 'Pisang Goreng Keju Karamel', 14000, 1, 14000, 'Extra Keju'),
('oit-03', 'ord-01', 'min-08', 'Es Teh Lemon Sereh', 10000, 1, 10000, 'Dingin Segar'),
('oit-04', 'ord-02', 'mkn-01', 'Nasi Goreng Spesial Pingopi', 25000, 1, 25000, 'Pedas Level 2'),
('oit-05', 'ord-02', 'min-02', 'Cappuccino Latte Art', 20000, 1, 20000, 'Hot, Tanpa Gula'),
('oit-06', 'ord-03', 'pkt-01', 'Paket Pagi Pingopi', 28000, 1, 28000, 'Kopi Susu Dingin');
