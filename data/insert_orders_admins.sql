USE photobooth_db;

INSERT INTO templates (name, category, preview_url, style_params, usage_count, activeness) VALUES
('The original', 'рамка', '/static/img/tpl-original.png', '{"color":"white"}', 124, TRUE),
('Cherry', 'рамка', '/static/img/tpl-cherry.png', '{"color":"red"}', 98, TRUE),
('Matcha', 'рамка', '/static/img/tpl-matcha.png', '{"color":"green"}', 76, TRUE),
('Midnight', 'стиль', '/static/img/tpl-midnight.png', '{"color":"dark"}', 54, TRUE),
('Lavender', 'коллаж', '/static/img/tpl-lavender.png', '{"color":"purple"}', 41, TRUE),
('Peach', 'коллаж', '/static/img/tpl-peach.png', '{"color":"peach"}', 38, TRUE),
('Sky', 'стиль', '/static/img/tpl-sky.png', '{"color":"blue"}', 29, TRUE);

INSERT INTO sessions (qr_token, template_id, created_at, expired_at) VALUES
('qr_retro_001', 1, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY)),
('qr_party_002', 2, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY)),
('qr_party_003', 2, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY)),
('qr_newyear_004', 5, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY)),
('qr_collage_005', 4, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY));

INSERT INTO orders (session_id, tariff_minutes, amount, payment_method, printed_count, printed) VALUES
(1, 5, 300.00, 'card', 5, TRUE),
(2, 10, 500.00, 'qr', 5, TRUE),
(3, 5, 300.00, 'card', 5, TRUE),
(4, 20, 800.00, 'card', 5, FALSE),
(5, 10, 500.00, 'qr', 0, FALSE);

INSERT INTO admins (email, password_hash, name, role) VALUES
('anna.sobinina13@gmail.com', 'hash1', 'Аня', 'admin'),
('alyonavik228@mail.ru', 'hash2', 'Алена', 'admin'),
('konnova.eva.06@mail.ru', 'hash3', 'Ева', 'admin');


