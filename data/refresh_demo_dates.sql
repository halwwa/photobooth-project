-- Обновляет даты тестовых данных, чтобы демо-ссылки снова были активны.
-- Запускать, когда страница сессии пишет "срок действия истёк"
-- или публичные ссылки стали "недоступны".

USE photobooth_db;

-- Workbench по умолчанию запрещает UPDATE без WHERE по ключу — отключаем для этого скрипта
SET SQL_SAFE_UPDATES = 0;

-- сессии: сдвигаем дату съёмки на сейчас, +30 дней действия (US-04)
UPDATE sessions
SET created_at = NOW(),
    expired_at = DATE_ADD(NOW(), INTERVAL 30 DAY);

-- публичные ссылки: +7 дней (US-07), отозванную share_ghi789 не трогаем
UPDATE share_links
SET created_at = NOW(),
    expired_at = DATE_ADD(NOW(), INTERVAL 7 DAY)
WHERE revoked = FALSE;

-- истёкшая ссылка share_old000 пусть остаётся истёкшей для демо:
UPDATE share_links
SET expired_at = DATE_SUB(NOW(), INTERVAL 1 DAY)
WHERE token = 'share_old000';
