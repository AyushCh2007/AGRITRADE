"""
db.py — Database connection helper for AgriTrade
MySQL 8.0 InnoDB connection pooling and query helpers.
Adheres strictly to CLAUDE.md:
- Raw parameterized SQL (%s) only.
- No ORM.
- Cursors and connections properly managed with try/finally.
- Dictionary cursor for clean field-level access in Jinja2 templates.
"""

import os
import mysql.connector
from dotenv import load_dotenv
from flask import g, has_app_context

# Load environment variables
_env_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), '.env')
if os.path.exists(_env_path):
    load_dotenv(_env_path)
load_dotenv()

DB_HOST = os.getenv('DB_HOST', 'localhost')
DB_PORT = int(os.getenv('DB_PORT', 3306))
DB_USER = os.getenv('DB_USER', 'root')
DB_PASSWORD = os.getenv('DB_PASSWORD', '')
DB_NAME = os.getenv('DB_NAME', 'agritrade_db')


def get_db():
    """
    Get or create a MySQL database connection.
    Reuses connection stored in Flask's g object during request lifecycle.
    """
    if has_app_context():
        if 'db' not in g or not g.db.is_connected():
            g.db = mysql.connector.connect(
                host=DB_HOST,
                port=DB_PORT,
                user=DB_USER,
                password=DB_PASSWORD,
                database=DB_NAME,
                autocommit=False
            )
        return g.db

    # Outside application context (CLI or background task)
    return mysql.connector.connect(
        host=DB_HOST,
        port=DB_PORT,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME,
        autocommit=False
    )


def close_db(e=None):
    """Closes database connection at end of request context."""
    if has_app_context():
        db = g.pop('db', None)
        if db is not None and db.is_connected():
            try:
                db.close()
            except Exception:
                pass


def query_all(sql, params=None):
    """
    Execute a SELECT query and return all matching rows as a list of dicts.
    Always uses raw parameterized queries with %s placeholders.
    """
    conn = get_db()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(sql, params or ())
        results = cursor.fetchall()
        return results if results is not None else []
    finally:
        cursor.close()
        if not has_app_context():
            conn.close()


def query_one(sql, params=None):
    """
    Execute a SELECT query and return a single row as a dict, or None.
    Always uses raw parameterized queries with %s placeholders.
    """
    conn = get_db()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(sql, params or ())
        result = cursor.fetchone()
        return result
    finally:
        cursor.close()
        if not has_app_context():
            conn.close()


def execute(sql, params=None, commit=True):
    """
    Execute an INSERT, UPDATE, or DELETE query.
    Commits by default and returns lastrowid (for INSERT) or rowcount (for UPDATE/DELETE).
    """
    conn = get_db()
    cursor = conn.cursor()
    try:
        cursor.execute(sql, params or ())
        if commit:
            conn.commit()
        last_id = cursor.lastrowid
        row_count = cursor.rowcount
        return last_id if last_id else row_count
    except Exception as exc:
        if commit:
            try:
                conn.rollback()
            except Exception:
                pass
        raise exc
    finally:
        cursor.close()
        if not has_app_context():
            conn.close()


def init_app(app):
    """Register teardown listener with the Flask app."""
    app.teardown_appcontext(close_db)
