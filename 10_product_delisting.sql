USE white_goose_db;

ALTER TABLE Products
  MODIFY stock_status ENUM('販售中','已售出','已下架') NOT NULL DEFAULT '販售中';
