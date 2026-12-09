USE white_goose_db;

ALTER TABLE Products
  ADD COLUMN image_path VARCHAR(255) DEFAULT NULL;
