# -*- coding: utf-8 -*-
"""
Щёлк! — сайт кафе с фотобудками.
Задача 4: привязка сайта к базе данных MySQL (photobooth_db).

Запуск:
    pip install -r requirements.txt
    # в DB_CONFIG прописать свой пароль MySQL
    python app.py
    # открыть http://127.0.0.1:5000/
"""
from datetime import datetime

import mysql.connector
from flask import (Flask, abort, redirect, render_template, request, session,
                   url_for)

app = Flask(__name__)
app.secret_key = 'photobooth-secret-change-me'

# --- Подключение к MySQL (поменяйте пароль на свой) ---
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'пароль',
    'database': 'photobooth_db',
}

# Категории в БД -> категории фильтров на сайте
CATEGORY_MAP = {'рамка': 'frames', 'коллаж': 'collages', 'стиль': 'styles'}
CATEGORY_TITLE = {'рамка': 'Рамка', 'коллаж': 'Коллаж', 'стиль': 'Стиль'}


def query(sql, params=(), one=False):
    """Выполняет SELECT и возвращает список словарей (или один словарь)."""
    conn = mysql.connector.connect(**DB_CONFIG)
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params)
        rows = cur.fetchall()
        if one:
            return rows[0] if rows else None
        return rows
    finally:
        conn.close()


def with_ui_category(templates):
    """Добавляет шаблонам категорию в терминах фильтров сайта."""
    for t in templates:
        t['ui_category'] = CATEGORY_MAP.get(t['category'], 'styles')
        t['category_title'] = CATEGORY_TITLE.get(t['category'], 'Стиль')
    return templates


# --- Главная: популярные шаблоны (топ по usage_count) ---
@app.route('/')
def index():
    popular = with_ui_category(query(
        "SELECT * FROM templates WHERE activeness = TRUE "
        "ORDER BY usage_count DESC LIMIT 4"))
    return render_template('index.html', popular=popular)


# --- US-06. Витрина шаблонов ---
@app.route('/templates')
def templates_catalog():
    top3 = with_ui_category(query(
        "SELECT * FROM templates WHERE activeness = TRUE "
        "ORDER BY usage_count DESC LIMIT 3"))
    others = with_ui_category(query(
        "SELECT * FROM templates WHERE activeness = TRUE "
        "AND id NOT IN (SELECT id FROM ("
        "  SELECT id FROM templates WHERE activeness = TRUE "
        "  ORDER BY usage_count DESC LIMIT 3) AS top_ids) "
        "ORDER BY category, name"))
    total = query("SELECT COUNT(*) AS c FROM templates WHERE activeness = TRUE",
                  one=True)['c']
    return render_template('templates_catalog.html',
                           top3=top3, others=others, total=total)


# --- US-04 / US-05. Страница сессии по QR-коду ---
@app.route('/s/<qr_token>')
def session_page(qr_token):
    sess = query(
        "SELECT s.*, t.name AS template_name, t.preview_url AS template_preview "
        "FROM sessions s JOIN templates t ON s.template_id = t.id "
        "WHERE s.qr_token = %s", (qr_token,), one=True)
    # ссылка старше 30 дней -> страница "срок истёк"
    if not sess or sess['expired_at'] < datetime.now():
        return render_template('session_expired.html'), 410
    photos = query(
        "SELECT * FROM photos WHERE session_id = %s ORDER BY sort_order",
        (sess['id'],))
    order = query(
        "SELECT tariff_minutes FROM orders WHERE session_id = %s LIMIT 1",
        (sess['id'],), one=True)
    share = query(
        "SELECT token FROM share_links WHERE session_id = %s "
        "AND revoked = FALSE AND expired_at > NOW() LIMIT 1",
        (sess['id'],), one=True)
    return render_template('session.html', sess=sess, photos=photos,
                           order=order, share=share)


# --- US-07. Публичная ссылка "Поделиться" ---
@app.route('/share/<token>')
def share_page(token):
    link = query("SELECT * FROM share_links WHERE token = %s",
                 (token,), one=True)
    # ссылка отозвана или старше 7 дней -> "недоступна"
    if not link or link['revoked'] or link['expired_at'] < datetime.now():
        return render_template('share_unavailable.html'), 410
    photos = query(
        "SELECT * FROM photos WHERE session_id = %s ORDER BY sort_order",
        (link['session_id'],))
    sess = query(
        "SELECT t.name AS template_name FROM sessions s "
        "JOIN templates t ON s.template_id = t.id WHERE s.id = %s",
        (link['session_id'],), one=True)
    # режим "только просмотр" или "просмотр и скачивание"
    template = 'share.html' if link['can_download'] else 'share_view.html'
    return render_template(template, link=link, photos=photos,
                           template_name=sess['template_name'])


# --- US-08. Админка ---
@app.route('/admin', methods=['GET', 'POST'])
def admin_login():
    if request.method == 'POST':
        admin = query(
            "SELECT * FROM admins WHERE email = %s AND is_active = TRUE",
            (request.form.get('login', ''),), one=True)
        # для учебного прототипа пароль сравнивается напрямую;
        # в бою здесь должна быть проверка хеша (см. практику по РЕЗБЕЗ!)
        if admin and admin['password_hash'] == request.form.get('password'):
            session['admin_id'] = admin['id']
            session['admin_name'] = admin['name']
            return redirect(url_for('admin_dashboard'))
        return render_template('admin_login.html',
                               error='Неверный логин или пароль')
    return render_template('admin_login.html')


@app.route('/admin/dashboard')
def admin_dashboard():
    if 'admin_id' not in session:
        return redirect(url_for('admin_login'))
    templates = query("SELECT * FROM templates ORDER BY usage_count DESC")
    stats = query(
        "SELECT COUNT(*) AS total, "
        "SUM(activeness = TRUE) AS active FROM templates", one=True)
    return render_template('admin_dashboard.html',
                           templates=templates, stats=stats,
                           admin_name=session.get('admin_name'))


@app.route('/admin/logout')
def admin_logout():
    session.clear()
    return redirect(url_for('admin_login'))


if __name__ == '__main__':
    # debug=True ТОЛЬКО для разработки! Перед сдачей/публикацией выключить.
    app.run(debug=True)
