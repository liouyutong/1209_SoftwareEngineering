CREATE DATABASE IF NOT EXISTS white_goose_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE white_goose_db;

CREATE TABLE Users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  avatar_url VARCHAR(255),
  bio VARCHAR(255),
  rating_score DECIMAL(3,2) DEFAULT 0,
  role ENUM('customer','admin') NOT NULL DEFAULT 'customer',
  status ENUM('active','suspended') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Anime_Series (
  series_id INT AUTO_INCREMENT PRIMARY KEY,
  series_name VARCHAR(100) NOT NULL,
  category_type VARCHAR(30) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Characters (
  character_id INT AUTO_INCREMENT PRIMARY KEY,
  series_id INT NOT NULL,
  character_name VARCHAR(100) NOT NULL,
  FOREIGN KEY (series_id) REFERENCES Anime_Series(series_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  seller_id INT NOT NULL,
  series_id INT,
  character_id INT,
  title VARCHAR(100) NOT NULL,
  description VARCHAR(1000),
  image_path VARCHAR(255) DEFAULT NULL,
  price DECIMAL(10,2) NOT NULL,
  stock_quantity INT NOT NULL DEFAULT 1,
  stock_status ENUM('販售中','已售出','已下架') NOT NULL DEFAULT '販售中',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (seller_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (series_id) REFERENCES Anime_Series(series_id) ON DELETE SET NULL,
  FOREIGN KEY (character_id) REFERENCES Characters(character_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Product_Images (
  image_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  image_url VARCHAR(255) NOT NULL,
  is_primary BOOLEAN DEFAULT FALSE,
  FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Product_Bundles (
  bundle_id INT AUTO_INCREMENT PRIMARY KEY,
  main_product_id INT NOT NULL,
  required_product_id INT NOT NULL,
  FOREIGN KEY (main_product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
  FOREIGN KEY (required_product_id) REFERENCES Products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Cart (
  cart_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_cart_user_product (user_id,product_id),
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  buyer_id INT NOT NULL,
  total_amount DECIMAL(10,2) NOT NULL,
  shipping_status ENUM('備貨中','已出貨','已送達') NOT NULL DEFAULT '備貨中',
  payment_status ENUM('未付款','已付款') NOT NULL DEFAULT '未付款',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (buyer_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Order_Items (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT,
  quantity INT NOT NULL,
  price_at_purchase DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  payment_method VARCHAR(30) NOT NULL,
  transaction_id VARCHAR(100),
  amount DECIMAL(10,2) NOT NULL,
  status ENUM('未付款','已付款','失敗') NOT NULL DEFAULT '未付款',
  paid_at DATETIME,
  UNIQUE KEY uk_payments_order (order_id),
  FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Wish_Trades (
  wish_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  target_series_id INT,
  description VARCHAR(1000) NOT NULL,
  trade_type ENUM('求換','求購') NOT NULL,
  status ENUM('尋找中','已達成') NOT NULL DEFAULT '尋找中',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (target_series_id) REFERENCES Anime_Series(series_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Chat_Rooms (
  room_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  seller_id INT,
  product_id INT,
  status ENUM('open','closed') DEFAULT 'open',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (seller_id) REFERENCES Users(user_id) ON DELETE SET NULL,
  FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Messages (
  message_id INT AUTO_INCREMENT PRIMARY KEY,
  room_id INT NOT NULL,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  product_id INT,
  content VARCHAR(1000) NOT NULL,
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (room_id) REFERENCES Chat_Rooms(room_id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Reviews (
  review_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  reviewer_id INT NOT NULL,
  target_user_id INT NOT NULL,
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment VARCHAR(1000),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
  FOREIGN KEY (reviewer_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (target_user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Revoked_Tokens (
  token_hash CHAR(64) PRIMARY KEY,
  user_id INT,
  revoked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME NOT NULL,
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Support_Requests (
  support_request_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  contact_name VARCHAR(100) NOT NULL,
  contact_phone VARCHAR(30) NOT NULL,
  contact_email VARCHAR(254),
  subject VARCHAR(150) NOT NULL,
  description TEXT NOT NULL,
  status ENUM('未處理','處理中','已完成') NOT NULL DEFAULT '未處理',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_support_status_created (status,created_at),
  KEY idx_support_user_created (user_id,created_at),
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_products_series_status ON Products(series_id,stock_status,created_at);
CREATE INDEX idx_products_character ON Products(character_id);
CREATE INDEX idx_messages_pair ON Messages(sender_id,receiver_id,sent_at);
CREATE INDEX idx_orders_buyer_created ON Orders(buyer_id,created_at);
CREATE INDEX idx_wishes_series_status ON Wish_Trades(target_series_id,status);
CREATE INDEX idx_payments_status ON Payments(status);
CREATE INDEX idx_revoked_expires ON Revoked_Tokens(expires_at);

INSERT INTO Users(username,email,password_hash,role) VALUES
('系統管理員','admin@whitegoose.com','$2y$10$AZLZE1KV4sNCQHFlJteETOeRKcl.3jWvQNn8Nb/puYD46llYoBfau','admin'),
('賣家小白','seller@whitegoose.com','$2y$10$lXgbZ055S.hSbR6axynbF.ae.s5CwUmODY5kdaYVIFWo0fliQ1eGG','customer'),
('買家小鵝','buyer@whitegoose.com','$2y$10$NRylTkm3a62dS2xSclmTu.nn7U7UcigIKQncoJX6GaWWSKvB4XMiG','customer'),
('交易夥伴','trader@whitegoose.com','$2y$10$WgI0ns/G.YogTPXKBG.rJefd1C.Eb2o/i4YykGTJm0Rf4YqSow8KG','customer');

INSERT INTO Anime_Series(series_name,category_type) VALUES
('咒術迴戰','動畫'),('間諜家家酒','漫畫'),('葬送的芙莉蓮','動畫'),('排球少年','動畫');
INSERT INTO Characters(series_id,character_name) VALUES
(1,'五條悟'),(1,'虎杖悠仁'),(2,'安妮亞'),(2,'約兒'),
(3,'芙莉蓮'),(3,'費倫'),(4,'日向翔陽'),(4,'影山飛雄');

INSERT INTO Products(seller_id,series_id,character_id,title,description,price,stock_quantity) VALUES
(2,1,1,'五條悟Q版公仔','全新未拆封',680,3),(2,1,2,'虎杖悠仁徽章','雙面亮膜',120,10),
(2,2,3,'安妮亞抱枕','限量款抱枕',450,5),(2,2,4,'約兒手辦','含展示盒',900,2),
(2,3,5,'芙莉蓮立牌','壓克力立牌',260,8),(2,3,6,'費倫掛件','含掛繩',180,12),
(2,4,7,'日向翔陽明信片','隨機十張',150,20),(2,4,8,'影山飛雄襟章','金屬徽章',220,6);

INSERT INTO Products(seller_id,series_id,character_id,title,description,price,stock_quantity)
SELECT 2, ((n-1)%4)+1, ((n-1)%8)+1, CONCAT('動漫周邊收藏品 ',n), '測試商品，支援20筆分頁瀏覽。', 100+n*10, 5+(n%5)
FROM (SELECT 1 n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20 UNION ALL SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL SELECT 24 UNION ALL SELECT 25) nums;

INSERT INTO Products(seller_id,series_id,character_id,title,description,price,stock_quantity) VALUES
(4,1,1,'五條悟透明卡','交易夥伴的庫存示範商品',80,4),
(4,3,5,'芙莉蓮收藏卡','交易夥伴的庫存示範商品',100,2);

INSERT INTO Product_Images(product_id,image_url,is_primary)
SELECT product_id,CONCAT('https://placehold.co/600x600/png?text=WhiteGoose-',product_id),TRUE FROM Products;

INSERT INTO Product_Bundles(main_product_id,required_product_id) VALUES
(1,2),(3,4);

INSERT INTO Wish_Trades(user_id,target_series_id,description,trade_type,status) VALUES
(3,1,'想交換五條悟角色立牌','求換','尋找中'),
(3,3,'徵求芙莉蓮全新徽章','求購','尋找中'),
(2,4,'影山飛雄立牌交換日向翔陽','求換','已達成');
