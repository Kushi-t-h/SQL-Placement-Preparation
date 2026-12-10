
-- Advanced SQL Practice
-- MySQL 8.0

-- 1. LeetCode 1204: Last Person to Fit in the Bus
WITH BusQueue AS (
    SELECT person_name,
           SUM(weight) OVER (
               ORDER BY turn
           ) AS total_weight
    FROM Queue
)
SELECT person_name
FROM BusQueue
WHERE total_weight <= 1000
ORDER BY total_weight DESC
LIMIT 1;


-- 2. LeetCode 602: Friend Requests II
WITH AllRequests AS (
    SELECT requester_id AS id, accepter_id AS friend_id
    FROM RequestAccepted

    UNION ALL

    SELECT accepter_id AS id, requester_id AS friend_id
    FROM RequestAccepted
)
SELECT id,
       COUNT(DISTINCT friend_id) AS num
FROM AllRequests
GROUP BY id
ORDER BY num DESC
LIMIT 1;


-- 3. LeetCode 626: Exchange Seats
SELECT
    CASE
        WHEN id % 2 = 1 AND id = (SELECT MAX(id) FROM Seat)
            THEN id
        WHEN id % 2 = 1 THEN id + 1
        ELSE id - 1
    END AS id,
    student
FROM Seat
ORDER BY id;


-- 4. LeetCode 1164: Product Price at a Given Date
SELECT
    p.product_id,
    COALESCE(latest.new_price, 10) AS price
FROM (
    SELECT DISTINCT product_id
    FROM Products
) p
LEFT JOIN (
    SELECT product_id, new_price
    FROM (
        SELECT product_id,
               new_price,
               ROW_NUMBER() OVER (
                   PARTITION BY product_id
                   ORDER BY change_date DESC
               ) AS rn
        FROM Products
        WHERE change_date <= '2019-08-16'
    ) ranked
    WHERE rn = 1
) latest
ON p.product_id = latest.product_id;


-- 5. LeetCode 1194: Tournament Winners
WITH PlayerPoints AS (
    SELECT first_player AS player_id,
           first_score AS score
    FROM Matches

    UNION ALL

    SELECT second_player AS player_id,
           second_score AS score
    FROM Matches
),
Totals AS (
    SELECT p.group_id,
           pp.player_id,
           SUM(pp.score) AS total_score
    FROM PlayerPoints pp
    JOIN Players p
    ON pp.player_id = p.player_id
    GROUP BY p.group_id, pp.player_id
),
Ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY group_id
               ORDER BY total_score DESC, player_id
           ) AS rn
    FROM Totals
)
SELECT group_id, player_id
FROM Ranked
WHERE rn = 1;
