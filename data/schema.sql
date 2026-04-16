-- 고객 테이블
CREATE TABLE IF NOT EXISTS customers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  memo TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 서비스 (시술 종류) 테이블
CREATE TABLE IF NOT EXISTS services (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  duration INTEGER DEFAULT 60
);

-- 예약 테이블
CREATE TABLE IF NOT EXISTS reservations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  customer_id INTEGER NOT NULL,
  service_id INTEGER NOT NULL,
  reserved_at DATETIME NOT NULL,
  status TEXT DEFAULT 'pending',
  notes TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  FOREIGN KEY (service_id) REFERENCES services(id)
);

-- 영수증 테이블
CREATE TABLE IF NOT EXISTS receipts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  reservation_id INTEGER,
  amount INTEGER NOT NULL,
  payment_method TEXT DEFAULT 'cash',
  paid_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (reservation_id) REFERENCES reservations(id)
);

-- 기본 서비스 데이터 삽입
INSERT INTO services (name, price, duration) VALUES
  ('커트', 15000, 30),
  ('펌', 80000, 120),
  ('염색', 70000, 90),
  ('클리닉', 30000, 45),
  ('매직스트레이트', 100000, 150);

-- 테스트용 고객 데이터
INSERT INTO customers (name, phone, email, memo) VALUES
  ('홍길동', '010-1111-1111', 'hong@example.com', ''),
  ('김철수', '010-2222-2222', 'kim@example.com', ''),
  ('이영희', '010-3333-3333', 'lee@example.com', '');
