# Bank Marketing Campaign Analysis (SQL Server)

Analysis of 45,211 phone contacts from a Portuguese retail bank's term-deposit campaign, written in T-SQL and run in SQL Server. The goal was to answer one question: **which contacts are worth calling, and where is the campaign wasting effort?**

## Business question

The bank calls customers to sell a term deposit. Most calls fail. Before the next campaign, marketing wants to know:

1. What is the baseline conversion rate?
2. Which customer segments convert far above or far below it?
3. Does the channel, the timing, or the number of attempts change the outcome?
4. What would a targeted list have looked like, and how much better would it have performed?

## Data

- **Source:** UCI Machine Learning Repository, *Bank Marketing* dataset (Moro, Cortez and Rita, 2014) - <https://archive.ics.uci.edu/dataset/222/bank+marketing>
- **File used:** `data/bank-full.csv` (semicolon-delimited, 45,211 rows, 17 columns, the original file from the archive)
- **What it is:** every phone contact made by one Portuguese retail bank between May 2008 and November 2010, with customer attributes, campaign attributes and whether the client subscribed to a term deposit (`y`).
- **Target column:** `y` = `yes` / `no`

| Column | Meaning |
| --- | --- |
| age, job, marital, education | Customer profile |
| default, balance, housing, loan | Credit in default, average yearly balance (EUR), housing loan, personal loan |
| contact, day, month, duration | Channel used, date of last contact, call length in seconds |
| campaign, pdays, previous, poutcome | Contacts in this campaign, days since previous contact (-1 = never), contacts before this campaign, outcome of the previous campaign |
| y | Subscribed to a term deposit |

## How to run it

1. Open SQL Server Management Studio (or Azure Data Studio) and connect to any local SQL Server instance.
2. Run `sql/01_create_database.sql` - creates the `BankMarketing` database and the `dbo.bank_contacts` table.
3. Run `sql/02_load_data.sql` - inserts all 45,211 rows. No file paths or bulk-load permissions needed.
4. Run `sql/03_analysis_queries.sql` - eleven queries, each labelled with the business question it answers.

Expected row count after step 3: `45211`.

## What the analysis found

**1. The campaign converts 11.70% of the people it calls.** 5,289 of 45,211 contacts subscribed.

**2. The previous campaign's outcome is the strongest signal in the data.**

| Previous campaign outcome | Contacts | Subscriptions | Conversion |
| --- | --- | --- | --- |
| Success | 1,511 | 978 | **64.73%** |
| Other | 1,840 | 307 | 16.68% |
| Failure | 4,901 | 618 | 12.61% |
| Unknown (never contacted) | 36,959 | 3,386 | 9.16% |

A customer who said yes before says yes again at 64.73%, 5.5x the campaign average. This one field splits the file into a warm list and a cold list.

**3. Who the customer is matters less than their history, but it still matters.** Retired customers convert at 22.79% and students at 28.68%, while blue-collar workers convert at 7.27% across 9,732 contacts - the largest single job group and the worst performer. Customers aged 60+ convert at 33.63%; the 40-49 band converts at 9.12%.

**4. Existing debt kills appetite for a new deposit.** Customers with no housing loan convert at 16.70%, those with one at 7.70%. With both a housing and a personal loan the rate falls to 6.07%.

**5. The channel matters.** Cellular calls convert at 14.92% and landline at 13.42%. The 13,020 contacts recorded as channel *unknown* convert at 4.07% - 28.8% of all the calling effort produces 10.0% of the subscriptions.

**6. May is where the campaign burns its budget.** May holds 13,766 contacts (30.45% of the whole campaign) and converts 6.72%, the worst month in the file. It produces 17.49% of subscriptions. The small months convert several times better: March 51.99% on 477 contacts, October 43.77% on 738, September 46.46% on 579, December 46.73% on 214.

**7. Repeating calls in the same campaign stops paying.** First contact converts at 14.60%; the sixth or later contact converts at 5.81%, on 4,355 attempts.

**8. Call length separates outcomes almost perfectly** - 0.19% for calls under a minute, 48.36% for calls over ten minutes. This is not usable for targeting: you only know the duration after the call, so it describes the conversation, not the customer. It does show that a short call is a wasted call.

**9. A targeted list would have looked like this.**

| Audience | Contacts | Subscriptions | Conversion |
| --- | --- | --- | --- |
| All contacts | 45,211 | 5,289 | 11.70% |
| Previous campaign succeeded | 1,511 | 978 | 64.73% |
| Previous success + called on cellular | 1,385 | 900 | 64.98% |
| Previous success + cellular + no housing loan | 940 | 662 | **70.43%** |

The last row is 2.1% of the contact volume and 12.5% of the subscriptions.

## Recommendations

1. **Call the previous-success list first.** 1,511 people, 64.73% conversion, no modelling needed - it is a `WHERE` clause.
2. **Drop or re-verify the "unknown" channel records.** 13,020 contacts at 4.07% is the cheapest volume to cut.
3. **Move budget out of May into September-December.** May has the most contacts and the worst conversion.
4. **Cap attempts at two or three per customer.** Beyond that the rate falls by more than half.
5. **Filter on existing loans when ranking the cold list.** A housing loan halves the conversion rate.

## Limitations

- `duration` is only known after the call, so any model using it would leak the answer. It is reported as an explanatory finding, not as a targeting rule.
- This is one bank, one product and 2008-2010 data. Rates will not transfer to another market unchanged.
- The data has no cost per call, so conversion rate is a proxy for value, not profit.
- Segments in the ranking query are limited to combinations with at least 200 contacts; smaller groups are too noisy to act on.

## Files

```
bank-marketing-campaign-analysis-sql/
├── data/
│   ├── bank-full.csv      original dataset (45,211 rows)
│   └── bank-names.txt     original attribute description
├── sql/
│   ├── 01_create_database.sql     database and table
│   ├── 02_load_data.sql           all 45,211 rows as INSERT statements
│   └── 03_analysis_queries.sql    the eleven analysis queries
└── README.md
```
