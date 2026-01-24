/* Task 1 */
/* Найти активные счета в EUR, открытые после 2024-01-01, отсортировать по дате открытия */
SELECT * from accounts
WHERE currency = 'EUR'
AND opened_at > '2024-01-01'
AND status = 'active'
ORDER BY opened_at;

/* Task 2 */
/* Вывести ФИО клиента, тип счета, валюту и статус счета */
SELECT clients.full_name,
    accounts.account_type,
    accounts.currency,
    accounts.status
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id;

/* Task 3 */
/* Вывести всех клиентов и количество их счетов (включая 0) */
SELECT clients.full_name,
    COUNT(accounts.account_id)
FROM clients
LEFT JOIN accounts ON clients.client_id = accounts.client_id
GROUP BY clients.client_id, clients.full_name;

/* Task 4 */
/* Найти клиентов, у которых больше 2 активных счетов */
SELECT clients.full_name
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
WHERE accounts.status = 'active'
GROUP BY clients.client_id, clients.full_name
HAVING COUNT(accounts.account_id) > 2;

/* Task 5 */
/* Найти счета, у которых сумма входящих операций (deposit + transfer_in) выше среднего по банку */
WITH incoming AS (
    SELECT account_id,
        SUM(amount) AS total_incoming
    FROM transactions
    WHERE txn_type IN ('deposit', 'transfer_in')
    GROUP BY account_id
),
avg AS (
    SELECT AVG(total_incoming) AS avg_incoming
    FROM incoming
)
SELECT incoming.account_id,
       incoming.total_incoming
FROM incoming
CROSS JOIN avg
WHERE incoming.total_incoming > avg.avg_incoming;

/* Task 6 */
/* Топ-5 клиентов по сумме всех операций (оборот) за 2025 год */
SELECT clients.full_name,
    SUM(transactions.amount) AS total
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN transactions ON accounts.account_id = transactions.account_id
WHERE EXTRACT(YEAR FROM transactions.txn_date) = 2025
GROUP BY clients.client_id, clients.full_name
ORDER BY total DESC
LIMIT 5;

/* Task 7 */
/* Определить “активность клиента” по количеству операций за последние 90 дней:
    0 операций → inactive
    1–5 → low
    6–20 → medium
    20 → high */
WITH transaction_counts AS (
    SELECT clients.client_id,
        clients.full_name,
        COUNT(transactions.transaction_id) AS transaction_count
    FROM clients
    LEFT JOIN accounts ON clients.client_id = accounts.client_id
    LEFT JOIN transactions ON accounts.account_id = transactions.account_id
        AND transactions.txn_date >= CURRENT_DATE - INTERVAL '90 days'
    GROUP BY clients.client_id, clients.full_name
)
SELECT full_name,
    CASE
        WHEN transaction_count = 0 THEN 'inactive'
        WHEN transaction_count BETWEEN 1 AND 5 THEN 'low'
        WHEN transaction_count BETWEEN 6 AND 20 THEN 'medium'
        WHEN transaction_count > 20 THEN 'high'
    END
FROM transaction_counts;

/* Task 8 */
/* Найти кредиты, по которым сумма успешных платежей < 50% от principal */
SELECT loans.loan_id,
    clients.full_name,
    loans.principal,
    SUM(loan_payments.amount)
FROM loans
JOIN clients ON loans.client_id = clients.client_id
LEFT JOIN loan_payments ON loans.loan_id = loan_payments.loan_id
    AND loan_payments.status = 'success'
GROUP BY loans.loan_id, clients.full_name, loans.principal
HAVING SUM(loan_payments.amount) < loans.principal * 0.5;

/* Task 9 */
/* Показать все активные карты и кому они принадлежат (ФИО, account_id, срок действия) */
SELECT clients.full_name,
       cards.account_id,
       cards.issued_at,
       cards.expires_at
FROM cards
JOIN accounts ON cards.account_id = accounts.account_id
JOIN clients ON accounts.client_id = clients.client_id
WHERE cards.status = 'active';

/* Task 10 */
/* Для каждого счета посчитать: количество операций и сумму списаний (withdrawal + transfer_out + fee) */
SELECT accounts.account_id,
    COUNT(transactions.transaction_id),
    SUM(
        CASE
            WHEN transactions.txn_type IN ('withdrawal', 'transfer_out', 'fee') THEN transactions.amount
            ELSE 0
        END)
FROM accounts
LEFT JOIN transactions ON accounts.account_id = transactions.account_id
GROUP BY accounts.account_id;