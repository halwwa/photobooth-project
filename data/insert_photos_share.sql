USE photobooth_db;

-- Фото сессий (по US-03 печатается 5 фото на человека)
INSERT INTO photos (session_id, file_url, sort_order) VALUES
(1, '/photos/s1_1.jpg', 1),
(1, '/photos/s1_2.jpg', 2),
(1, '/photos/s1_3.jpg', 3),
(1, '/photos/s1_4.jpg', 4),
(1, '/photos/s1_5.jpg', 5),
(2, '/photos/s2_1.jpg', 1),
(2, '/photos/s2_2.jpg', 2),
(2, '/photos/s2_3.jpg', 3),
(2, '/photos/s2_4.jpg', 4),
(2, '/photos/s2_5.jpg', 5),
(3, '/photos/s3_1.jpg', 1),
(3, '/photos/s3_2.jpg', 2),
(3, '/photos/s3_3.jpg', 3),
(4, '/photos/s4_1.jpg', 1),
(4, '/photos/s4_2.jpg', 2);

INSERT INTO share_links (session_id, token, can_download, revoked, expired_at) VALUES
(1, 'share_abc123', TRUE, FALSE, DATE_ADD(NOW(), INTERVAL 7 DAY)),
(2, 'share_def456', FALSE, FALSE, DATE_ADD(NOW(), INTERVAL 7 DAY)),
(3, 'share_ghi789', TRUE, TRUE, DATE_ADD(NOW(), INTERVAL 7 DAY)),
(4, 'share_old000', FALSE, FALSE, DATE_SUB(NOW(), INTERVAL 1 DAY));
