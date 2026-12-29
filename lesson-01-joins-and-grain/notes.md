# Lesson 1: Joins and grain

## In my own words

Learned the importance of knowing granularity in tables and how this can affect aggregations. 
Also did not know there could be multiple 'JOIN' statements

## 1. INNER JOIN and LEFT JOIN

```sql
SELECT c.name, o.order_id
FROM customers c
INNER JOIN orders o ON o.customer_id = c.customer_id;
```

This gives 5 rows. Dev is missing because Dev has no orders. Change `INNER` to `LEFT` and you get 6 rows, with NULL for Dev's `order_id`.

- **INNER** keeps only the rows that match in both tables.
- **LEFT** keeps every row from the first table, with NULLs where there is no match.

## 2. Grain: what does one row mean?

Say it out loud for every table:

- `customers`: one row per customer
- `orders`: one row per order
- `order_items`: one row per product on an order

A join can change the grain. Join orders to items and you no longer have one row per order:

```sql
SELECT o.order_id, o.delivery_fee, i.product
FROM orders o
LEFT JOIN order_items i ON i.order_id = o.order_id
ORDER BY o.order_id, i.product;
```

| order_id | delivery_fee | product |
|---|---|---|
| 101 | 5 | Beans |
| 101 | 5 | Filter |
| 101 | 5 | Mug |
| 102 | 5 | Beans |
| 103 | 3 | Grinder |
| 103 | 3 | Mug |
| 104 | 4 | Beans |
| 105 | 6 | NULL |

Order 101's £5 fee now appears three times. The real total of all fees is £23, but `SUM(o.delivery_fee)` on this join returns **£36**.

## 3. The fix: aggregate first, then join

Bring the items up to one row per order before joining:

```sql
SELECT o.order_id, o.delivery_fee, t.item_total
FROM orders o
LEFT JOIN (
  SELECT order_id, SUM(qty * unit_price) AS item_total
  FROM order_items
  GROUP BY order_id
) t ON t.order_id = o.order_id;
```

This gives 5 rows, one per order, and the fees add up to £23 again.

The query in brackets is a **subquery**: SQL runs it and treats the result like a table. The `t` is a nickname (alias) for that result. SQLite lets you leave the alias off, but some databases don't, so always add one.

### When do you need the subquery?

Ask two questions before writing the query:

1. Which table does the number I'm summing live in?
2. Will the join repeat that table's rows?

If the answer to 2 is yes, aggregate first. If not, a plain join and `GROUP BY` is fine. For example, this only sums from the most detailed table, so each item is counted once and the total is right:

```sql
SELECT o.order_id, SUM(i.qty * i.unit_price) AS item_total
FROM orders o
LEFT JOIN order_items i ON i.order_id = o.order_id
GROUP BY o.order_id;
```

## The trap: "fixing" it with DISTINCT

```sql
SELECT SUM(DISTINCT o.delivery_fee) AS total_fees
FROM orders o
LEFT JOIN order_items i ON i.order_id = o.order_id;
```

This looks clever but returns **£18**, not £23. Orders 101 and 102 both have a £5 fee, and `DISTINCT` counts that 5 only once. It removes duplicate *values*, not duplicate *orders*.

**Habit to build:** compare the row count before and after every join. If it grew, check what you're summing.

## Points from marking

- **Count a column from the right-hand table.** After a `LEFT JOIN`, `COUNT(o.customer_id)` gives Dev 0 because it ignores NULLs. `COUNT(*)` counts the row itself, so it would give Dev 1.
- **Group it or aggregate it.** In a `GROUP BY` query, every column in the `SELECT` should be in the `GROUP BY` or inside an aggregate such as `SUM` or `COUNT`. In exercise 3, leaving the `SUM` off the item sales made SQLite show just one of Amara's two orders (£34 instead of £44). Many databases would give an error instead.
- **Group by the ID as well as the name.** `GROUP BY c.customer_id, c.name` is safer than the name alone, because two customers with the same name would be merged into one.
