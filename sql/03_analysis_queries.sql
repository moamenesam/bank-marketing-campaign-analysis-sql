/* ============================================================
   Bank Marketing Campaign Analysis
   03 - Analysis queries
   Run 01_create_database.sql then 02_load_data.sql first.
   Each query answers one business question. Comments give the
   question, and the README records the result of each one.
   ============================================================ */

/* Q1. What is the overall conversion rate of the campaign? */
SELECT COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts;

/* Q2. Which job groups convert best, and how much better than the
       campaign average (lift = segment rate / overall rate)? */
WITH g AS (
    SELECT job,
           COUNT(*) AS contacts,
           SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions
    FROM dbo.bank_contacts
    GROUP BY job
), base AS (
    SELECT SUM(subscriptions) * 1.0 / SUM(contacts) AS base_rate FROM g
)
SELECT g.job, g.contacts, g.subscriptions,
       CAST(g.subscriptions * 100.0 / g.contacts AS DECIMAL(10,2)) AS conversion_rate_pct,
       CAST((g.subscriptions * 1.0 / g.contacts) / base.base_rate AS DECIMAL(10,2)) AS lift_vs_average
FROM g CROSS JOIN base
ORDER BY conversion_rate_pct DESC;

/* Q3. Does age change the outcome? */
SELECT CASE WHEN age <= 29 THEN '1. 29 and under'
            WHEN age <= 39 THEN '2. 30-39'
            WHEN age <= 49 THEN '3. 40-49'
            WHEN age <= 59 THEN '4. 50-59'
            ELSE '5. 60 and over' END AS age_band,
       COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts
GROUP BY CASE WHEN age <= 29 THEN '1. 29 and under'
              WHEN age <= 39 THEN '2. 30-39'
              WHEN age <= 49 THEN '3. 40-49'
              WHEN age <= 59 THEN '4. 50-59'
              ELSE '5. 60 and over' END
ORDER BY age_band;

/* Q4. How is the campaign's effort distributed across months, and what
       share of the subscriptions does each month bring in? */
SELECT [month],
       COUNT(*) AS contacts,
       CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(10,2)) AS pct_of_all_contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / SUM(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END)) OVER () AS DECIMAL(10,2)) AS pct_of_all_subscriptions
FROM dbo.bank_contacts
GROUP BY [month]
ORDER BY contacts DESC;

/* Q5. How much does call length relate to the result?
       Note: duration is only known after the call, so it explains
       outcomes, it cannot be used to decide who to call. */
SELECT CASE WHEN duration <= 60 THEN '1. 60s or less'
            WHEN duration <= 120 THEN '2. 61-120s'
            WHEN duration <= 300 THEN '3. 121-300s'
            WHEN duration <= 600 THEN '4. 301-600s'
            ELSE '5. more than 600s' END AS call_length_band,
       COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts
GROUP BY CASE WHEN duration <= 60 THEN '1. 60s or less'
              WHEN duration <= 120 THEN '2. 61-120s'
              WHEN duration <= 300 THEN '3. 121-300s'
              WHEN duration <= 600 THEN '4. 301-600s'
              ELSE '5. more than 600s' END
ORDER BY call_length_band;

/* Q6. Do repeated calls in the same campaign keep paying off? */
SELECT CASE WHEN campaign >= 6 THEN '6 or more' ELSE CAST(campaign AS VARCHAR(2)) END AS contact_attempt,
       COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts
GROUP BY CASE WHEN campaign >= 6 THEN '6 or more' ELSE CAST(campaign AS VARCHAR(2)) END
ORDER BY contact_attempt;

/* Q7. Does the outcome of the previous campaign predict the next one? */
SELECT poutcome AS previous_campaign_outcome,
       COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts
GROUP BY poutcome
ORDER BY conversion_rate_pct DESC;

/* Q8. Do existing loans change the appetite for a term deposit? */
SELECT housing AS has_housing_loan, loan AS has_personal_loan,
       COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts
GROUP BY housing, loan
ORDER BY conversion_rate_pct DESC;

/* Q9. Which contact channel is worth the call? */
SELECT contact AS contact_channel,
       COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct,
       CAST(AVG(duration * 1.0) AS DECIMAL(10,1)) AS avg_call_seconds
FROM dbo.bank_contacts
GROUP BY contact
ORDER BY conversion_rate_pct DESC;

/* Q10. Rank the segments big enough to be worth targeting.
        A segment is a combination of previous outcome, channel and
        housing loan. Only segments with at least 200 contacts are kept
        so a handful of lucky calls cannot top the list. */
WITH seg AS (
    SELECT poutcome, contact, housing,
           COUNT(*) AS contacts,
           SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions
    FROM dbo.bank_contacts
    GROUP BY poutcome, contact, housing
    HAVING COUNT(*) >= 200
)
SELECT ROW_NUMBER() OVER (ORDER BY seg.subscriptions * 1.0 / seg.contacts DESC) AS segment_rank,
       seg.poutcome, seg.contact, seg.housing,
       seg.contacts, seg.subscriptions,
       CAST(seg.subscriptions * 100.0 / seg.contacts AS DECIMAL(10,2)) AS conversion_rate_pct
FROM seg
ORDER BY segment_rank;

/* Q11. What would a targeted list have looked like? Compare the whole
        base against the two strongest rules found above. */
SELECT 'All contacts' AS audience, COUNT(*) AS contacts,
       SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) AS subscriptions,
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS conversion_rate_pct
FROM dbo.bank_contacts
UNION ALL
SELECT 'Previous campaign succeeded', COUNT(*), SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END),
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2))
FROM dbo.bank_contacts WHERE poutcome = 'success'
UNION ALL
SELECT 'Previous campaign succeeded and called on cellular', COUNT(*), SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END),
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2))
FROM dbo.bank_contacts WHERE poutcome = 'success' AND contact = 'cellular'
UNION ALL
SELECT 'Called on cellular, no housing loan, previous success', COUNT(*), SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END),
       CAST(SUM(CASE WHEN y = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(10,2))
FROM dbo.bank_contacts WHERE contact = 'cellular' AND housing = 'no' AND poutcome = 'success';
