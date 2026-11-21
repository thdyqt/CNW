-- Migration: Tao bang quan ly danh gia tour (tour_reviews)
-- Ho tro danh gia sau khi don hang hoan thanh, phan hoi (reply), sua, xoa va quan ly admin

USE `tour_management`;

CREATE TABLE IF NOT EXISTS `tour_reviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `tour_id` int(11) NOT NULL COMMENT 'ID cua tour duoc danh gia',
  `user_id` int(11) DEFAULT NULL COMMENT 'ID khach hang trong bang users',
  `order_id` int(11) DEFAULT NULL COMMENT 'ID don hang da hoan thanh',
  `parent_id` int(11) DEFAULT NULL COMMENT 'ID danh gia goc neu day la phan hoi/reply',
  `rating` int(11) DEFAULT 5 COMMENT 'So sao danh gia 1-5 sao, reply la 0 hoac NULL',
  `comment` text NOT NULL COMMENT 'Noi dung danh gia hoac cau tra loi',
  `user_name` varchar(255) DEFAULT NULL COMMENT 'Ten nguoi danh gia hoac phan hoi',
  `user_avatar` varchar(255) DEFAULT '/admin/assets/images/AvatarIcon2.jpg',
  `is_admin_reply` tinyint(1) DEFAULT 0 COMMENT '1 neu la admin/nhan vien tra loi',
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted` tinyint(1) DEFAULT 0 COMMENT '0: hoat dong, 1: da xoa',
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_tour_id` (`tour_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
