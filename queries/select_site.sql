-- запросы для страниц сайта

-- 1. US-04/US-05. Страница сессии по QR-коду: галерея фото + название шаблона
-- (открывается только если сессия ещё действует - 30 дней)
SELECT
    s.id AS session_id,
    s.created_at AS session_date,
    t.name AS template_name,
    p.file_url,
    p.sort_order
FROM sessions s
JOIN templates t ON s.template_id = t.id
JOIN photos p ON p.session_id = s.id
WHERE s.qr_token = 'qr_retro_001'
  AND s.expired_at > NOW()
ORDER BY p.sort_order;


-- 2. US-07. Публичная ссылка "Поделиться": показываем фото,
-- только если ссылка не отозвана и не истекла (7 дней)
SELECT
    sl.can_download,
    p.file_url,
    p.sort_order
FROM share_links sl
JOIN photos p ON p.session_id = sl.session_id
WHERE sl.token = 'share_abc123'
  AND sl.revoked = FALSE
  AND sl.expired_at > NOW()
ORDER BY p.sort_order;


-- 3. US-06. Витрина шаблонов: все активные шаблоны с превью, по категориям
SELECT id, name, category, preview_url
FROM templates
WHERE activeness = TRUE
ORDER BY category, name;


-- 4. US-06. Отметка "Популярное": топ-3 шаблона по частоте использования
SELECT id, name, category, preview_url, usage_count
FROM templates
WHERE activeness = TRUE
ORDER BY usage_count DESC
LIMIT 3;


-- 5. US-08. Статистика для админки: популярность и выручка по каждому шаблону
SELECT
    t.name,
    t.category,
    t.usage_count,
    t.activeness,
    COALESCE(SUM(o.amount), 0) AS total_revenue
FROM templates t
LEFT JOIN sessions s ON s.template_id = t.id
LEFT JOIN orders o ON o.session_id = s.id
GROUP BY t.id, t.name, t.category, t.usage_count, t.activeness
ORDER BY t.usage_count DESC;
