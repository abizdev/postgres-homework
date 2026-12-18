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

SELECT u.id as user_id,
       u.name as user_name,
       COUNT(o.id) as completed_orders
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
SELECT u.id, SUM(o.total)
FROM users u
JOIN orders o ON o.user_id = u.id
WHERE o.status = 'completed'
GROUP BY u.id, o.status;

/*
### Задание 3. `COUNT(*)` и `COUNT(column)`
Для пользователя без заказов сравни результаты `COUNT(*)` и `COUNT(o.id)` при `LEFT JOIN`. Объясни разницу.
*/

-- count(*) - считает все строки, count(o.id) - считает строки у которых есть заказ
select u.id as user_id, count(*), count(o.id)
from users as u
left join orders as o on o.user_id = u.id
group by u.id;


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
WHERE id > 103 and created_at = '2025-02-05'
ORDER BY created_at DESC, id DESC
LIMIT 20;

/*
### Задание 6. Индекс и условие
Для поиска заказов за день используется условие:

```sql
WHERE DATE(created_at) = DATE '2025-02-05'
```
Перепиши условие диапазоном по `created_at`. Предложи индекс для этого запроса.
*/
WHERE created_at >= TIMESTAMP '2025-02-05 00:00:00' AND created_at < TIMESTAMP '2025-02-06 00:00:00';

create index idx_created on orders (created_at);


