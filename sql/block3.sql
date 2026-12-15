/*
### Задание 1. `LEFT JOIN` и фильтрация
Дан запрос:

```sql
SELECT u.id, COUNT(o.id)
FROM users u
LEFT JOIN orders o ON o.user_id = u.id
WHERE o.status = 'completed'
GROUP BY u.id;
```
Какие пользователи попадут в результат? Измени запрос так, чтобы в результате были все пользователи,
а число завершённых заказов у пользователя без таких заказов было равно нулю.
*/

-- Ревью · Блок 3, №1. Исправленный запрос есть. Добавь ответ на первую часть задания: кто попадёт в исходный результат?
SELECT u.id, COUNT(o.id)
FROM users u
LEFT JOIN orders o ON o.user_id = u.id and o.status = 'completed'
GROUP BY u.id;

/*
### Задание 2. Размножение строк
Дан запрос:

```sql
SELECT u.id, SUM(o.total)
FROM users u
         JOIN orders o ON o.user_id = u.id
         JOIN order_items i ON i.order_id = o.id
GROUP BY u.id;
```
Объясни, почему сумма может оказаться завышенной.
Перепиши запрос так, чтобы сумма заказов пользователя считалась корректно.
*/

-- сумма считаеться не правильно так как в ответ включены и отмененные заказы, а нужно посчитать только по завершенным заказам
-- Ревью · Блок 3, №2. Сумма заказа 103 учитывается дважды из-за двух строк в order_items. Фильтр по статусу не устраняет повтор и исключает часть заказов, хотя задание просит посчитать сумму заказов пользователя.
SELECT u.id, SUM(o.total)
FROM users u
JOIN orders o ON o.user_id = u.id
JOIN order_items i ON i.order_id = o.id
WHERE o.status = 'completed'
GROUP BY u.id, o.status;

/*
### Задание 3. `COUNT(*)` и `COUNT(column)`
Для пользователя без заказов сравни результаты `COUNT(*)` и `COUNT(o.id)` при `LEFT JOIN`. Объясни разницу.
*/

-- count(*) - считает все строки, count(o.id) - считает строки у которых есть заказ
-- Ревью · Блок 3, №3. Запрос выводит общие счётчики по всей выборке. В решении не показаны оба значения для одного пользователя без заказов.
select count(*), count(o.id)
from users as u
left join orders as o on o.user_id = u.id


/*
### Задание 4. `NULL`
В таблице `orders` поле `status` допускает `NULL`.
Чем будут отличаться условия `status <> 'cancelled'` и `status IS DISTINCT FROM 'cancelled'`?
*/

-- тем что IS DISTINCT FROM будет включать в результат статусы со значением NULL, а <> нет


/*
### Задание 5. Пагинация
Есть запрос списка заказов:

```sql
SELECT id, created_at, total
FROM orders
ORDER BY created_at DESC, id DESC
LIMIT 20 OFFSET 100000;
```
Перепиши его для следующей страницы через keyset pagination.
Последняя запись предыдущей страницы имеет `created_at = '2025-02-05'`, `id = 103`.
*/

SELECT id, created_at, total
FROM orders
-- Ревью · Блок 3, №5. Сравнение только по id не учитывает порядок по дате. На исходных данных 104 и 105 окажутся в результате, хотя они стоят перед курсором.
WHERE id > 103
ORDER BY created_at DESC, id DESC
LIMIT 20


/*
### Задание 6. Индекс и условие
Для поиска заказов за день используется условие:

```sql
WHERE DATE(created_at) = DATE '2025-02-05'
```
Перепиши условие диапазоном по `created_at`. Предложи индекс для этого запроса.
*/
WHERE created_at >= TIMESTAMP '2025-02-05 00:00:00' AND created_at < TIMESTAMP '2025-02-06 00:00:00'

-- Ревью · Блок 3, №6. Диапазон задан верно. DDL индекса в текущем виде не выполнится. Проверь синтаксис имени индекса и имя таблицы.
create index idx_created at on table_name (created_at)


