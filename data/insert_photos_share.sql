USE photobooth_db;

-- Фото сессий (по US-03 печатается 5 фото на человека)
INSERT INTO photos (session_id, file_url, sort_order) VALUES
(1, '/static/img/frame-01.jpg', 1),
(1, '/static/img/frame-02.jpg', 2),
(1, '/static/img/frame-03.jpg', 3),
(2, '/static/img/frame-01.jpg', 1),
(2, '/static/img/frame-02.jpg', 2),
(2, '/static/img/frame-03.jpg', 3),
(3, '/static/img/frame-01.jpg', 1),
(3, '/static/img/frame-02.jpg', 2),
(3, '/static/img/frame-03.jpg', 3),
(4, '/static/img/frame-01.jpg', 1),
(4, '/static/img/frame-02.jpg', 2);

INSERT INTO share_links (session_id, token, can_download, revoked, expired_at) VALUES
(1, 'share_abc123', TRUE, FALSE, DATE_ADD(NOW(), INTERVAL 7 DAY)),
(2, 'share_def456', FALSE, FALSE, DATE_ADD(NOW(), INTERVAL 7 DAY)),
(3, 'share_ghi789', TRUE, TRUE, DATE_ADD(NOW(), INTERVAL 7 DAY)),
(4, 'share_old000', FALSE, FALSE, DATE_SUB(NOW(), INTERVAL 1 DAY));
