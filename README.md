# Data Platform

Локальная платформа данных для ритейла. Цель проекта — проследить заказ от события до витрины, разобрать сбой загрузки и показать на собеседовании, как меняется производительность SQL по результатам реальных замеров.

## Текущее состояние

На этапе 0 подготовлены структура репозитория, правила работы и список исключений Git.

На этапе 1 PostgreSQL 17 запускается локально через Docker Compose.
Для подключения и работы с SQL используется DBeaver Community для Windows.

## Запуск PostgreSQL и подключение из DBeaver

1. Открой Docker Desktop и дождись запуска движка. Открой PowerShell в папке проекта (Set-Location -LiteralPath 'C:\Users\Dimon\Documents\ChatGPT\Data Platform').
2. Проверь конфигурацию и запусти базу.

   ```powershell
   Set-Location -LiteralPath 'C:\Users\Dimon\Documents\ChatGPT\Data Platform'
   docker compose config --quiet
   docker compose up -d --wait postgres
   docker compose ps
   ```

3. В DBeaver выбери **New Database Connection → PostgreSQL**. Укажи хост `127.0.0.1`,
   порт `5432`, базу `data_platform`
   и пользователя `data_platform`. Возьми пароль из `POSTGRES_PASSWORD` в `.env`.
   Нажми **Test Connection**, при запросе скачай драйвер PostgreSQL и нажми **Finish**.
4. Открой **SQL Editor → New SQL Script** для этого подключения и выполни `SELECT 1;`
   клавишами **Ctrl+Enter**. В сетке результатов появится `1`.

Для просмотра логов выполни `docker compose logs --tail 50 postgres`.
Команда `docker compose stop postgres` останавливает контейнер.
Команда `docker compose down` удаляет контейнер и сеть, сохраняя именованный том.
При следующем `docker compose up -d --wait postgres` база снова использует этот том.
Переменные `POSTGRES_DB`, `POSTGRES_USER` и `POSTGRES_PASSWORD` создают базу и
пользователя при первом запуске с пустым томом. Редактирование `.env` после этого
само по себе не меняет пароль в PostgreSQL.

## Запланировано

- Реализовать поток «Python-генератор заказов → Kafka → Python consumer → PostgreSQL (слой raw) → модели хранилища и витрина в dbt».
- Воспроизвести сбой загрузки и описать диагностику и восстановление.
- Сравнить планы выполнения и замеры времени SQL-запроса до и после оптимизации.
