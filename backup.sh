#!/bin/bash
# Скрипт ежедневного резервного копирования БД СКУД
# Автор: Студент РХТУ (Вариант 29)

DATE=$(date +%Y-%m-%d)
BACKUP_DIR="/var/backups/access_control"
DB_USER="root"
DB_PASS="secure_password_here"
DB_NAME="access_control"

# Создаем папку для бэкапов, если её нет
mkdir -p $BACKUP_DIR

# Создание дампа базы данных
mysqldump -u $DB_USER -p$DB_PASS $DB_NAME > $BACKUP_DIR/skd_db_$DATE.sql

# Сжатие архива для экономии места
gzip $BACKUP_DIR/skd_db_$DATE.sql

# Удаление резервных копий старше 30 дней
find $BACKUP_DIR -name '*.sql.gz' -mtime +30 -delete

echo "Резервное копирование БД СКУД успешно завершено: $DATE"
