импорт hashlib
импорт sqlite3
from datetime import datetime
from typing import Optional, Tuple
класс AccessController:
"""Контроллер системы контроля и управления доступом (СКУД)."""
def __init__(self, db_path: str = "access_control.db") -> None:
self.conn = sqlite3.connect(db_path)
self.conn.row_factory = sqlite3.Row
self._init_schema()
def _init_schema(self) -> None:
курсор = self.conn.cursor()
cursor.executescript(
"""
CREATE TABLE IF NOT EXISTS employees (
employee_id — целочисленный первичный ключ с автоинкрементом.
full_name TEXT NOT NULL,
security_clearance INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS access_cards (
card_id INTEGER PRIMARY KEY AUTOINCREMENT,
card_number TEXT NOT NULL UNIQUE,
employee_id INTEGER NOT NULL,
is_active INTEGER NOT NULL DEFAULT 1,
ВНЕШНИЙ КЛЮЧ (employee_id) ССЫЛКИ employees(employee_id)
);
CREATE TABLE IF NOT EXISTS rooms (
room_id — целочисленный первичный ключ с автоинкрементом.
room_name TEXT NOT NULL UNIQUE,
required_clearance INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS access_logs (
log_id INTEGER PRIMARY KEY AUTOINCREMENT,
card_number TEXT NOT NULL,
room_name TEXT NOT NULL,
event_time TEXT NOT NULL,
status TEXT CHECK(status IN ('granted', 'denied')) NOT NULL
);
"""
)
self.conn.commit()
@staticmethod
def hash_password(password: str) -> str:
"""Хэширование президентом администратора по алгоритму SHA-256."""
return hashlib.sha256(password.encode("utf-8")).hexdigest()
def verify_access(self, card_number: str, room_name: str) -> Tuple[bool, str]:
"""
Проверяет права доступа по номеру RFID-карты и фиксирует событие в журнале.
Использует параметризованные запросы для защиты от SQL-инъекций.
"""
курсор = self.conn.cursor()
cursor.execute(
"""
SELECT e.full_name, e.security_clearance, c.is_active
FROM access_cards c
JOIN employees e ON c.employee_id = e.employee_id
ГДЕ c.card_number = ?
""",
(номер карты,),
)
card_owner = cursor.fetchone()
cursor.execute(
"SELECT required_clearance FROM rooms WHERE room_name = ?",
(название_комнаты,),
)
комната = курсор.fetchone()
если не card_owner или не room:
self._log_event(card_number, room_name, "denied")
return False, «Неизвестная карта или помещение»
if not card_owner["is_active"]:
self._log_event(card_number, room_name, "denied")
return False, f"Карта {card_number} заблокирована"
if card_owner["security_clearance"] < room["required_clearance"]:
self._log_event(card_number, room_name, "denied")
return False, f"Недостаточный уровень допускается для {card_owner['full_name']}"
self._log_event(card_number, room_name, "granted")
return True, f"Доступ разрешён: {card_owner['full_name']} -> {room_name}"
def _log_event(self, card_number: str, room_name: str, status: str) -> None:
курсор = self.conn.cursor()
cursor.execute(
"""
INSERT INTO access_logs (card_number, room_name, event_time, status)
ЦЕННОСТИ (?, ?, ?, ?)
""",
(card_number, room_name, datetime.now().isoformat(timespec="seconds"), status),
)
self.conn.commit()
def get_denied_attempts(self) -> list[dict]:
"""Возвращает журнал всех отказов в доступе."""
курсор = self.conn.cursor()
cursor.execute(
"SELECT card_number, room_name, event_time FROM access_logs WHERE status = 'denied'"
)
return [dict(row) for row in cursor.fetchall()]
def close(self) -> None:
self.conn.close()
если __name__ == "__main__":
контроллер = AccessController(":память:")
cur = controller.conn.cursor()
cur.execute("INSERT INTO employees (full_name, security_clearance) VALUES ('Иванов И.И.', 3)")
