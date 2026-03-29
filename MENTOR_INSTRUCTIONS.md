# 📬 Инструкция для ментора

## Как проверить проект

### Вариант 1: DBeaver
1. Откройте DBeaver
2. Создайте 4 базы данных:
   - vehicles_db
   - racing_db
   - hotels_db
   - organization_db
3. Для каждой БД подключитесь и выполните по очереди:
   - 01_schema.sql
   - 02_data.sql
   - 03_solutions.sql
4. Сравните вывод с ожидаемыми результатами из задания

### Вариант 2: IntelliJ IDEA Database Tools
1. Откройте панель Database (справа)
2. Добавьте PostgreSQL подключение
3. Создайте БД и выполните скрипты через консоль

### Вариант 3: psql (командная строка)
psql -U postgres -c "CREATE DATABASE vehicles_db;"
psql -U postgres -d vehicles_db -f 01_vehicles/01_schema.sql
psql -U postgres -d vehicles_db -f 01_vehicles/02_data.sql
psql -U postgres -d vehicles_db -f 01_vehicles/03_solutions.sql
# Повторить для остальных 3 баз
