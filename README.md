# MarketZone --- Marketplace Promotion Efficiency & Incremental Profitability Analysis

**Portfolio project \| SQL Server 2022 · Power BI**\
**Domain:** E-commerce / Online Marketplace\
**Dataset:** Synthetic \| 11 tables \| 739,845 rows

------------------------------------------------------------------------

## 1. Executive summary

MarketZone is a fictional online marketplace that connects sellers with
customers. Sellers list products, customers place orders, and MarketZone
earns commission from eligible sales.

To encourage purchases, MarketZone runs five types of promotions: Flat
Discount, Percentage Discount, Free Shipping, Festival Offer and Seller
Boost. Promotions can increase sales activity, but they can also create
costs through platform-funded discounts, shipping subsidies, payment
processing, returns and campaign spending.

This project investigates whether promotions are generating profitable
growth or increasing sales activity while putting pressure on
contribution.

**Main question:** Are MarketZone's promotions creating incremental
contribution, or are the costs associated with those promotions
outweighing the value they generate?

### Headline result

Across the overall Treatment and Control comparison, Treatment customers
generated slightly higher GMV per assigned customer (₹227.70 versus
₹227.01), but lower operating contribution per assigned customer
(−₹16.10 versus ₹9.29). Each of the five promotion types had lower
Treatment contribution per assigned customer than Control.

This is a directional result from a synthetic dataset. It should not be
described as proof of causation without statistical testing and
validation of the experiment design.

------------------------------------------------------------------------

## 2. Business context and problem

MarketZone earns commission when eligible sales take place on its
marketplace. However, the marketplace also incurs costs, including:

-   Platform-funded discounts
-   Payment processing fees
-   Shipping subsidies
-   Return logistics costs
-   Commission reversals
-   Campaign media and operating expenses

A campaign can increase GMV without improving MarketZone's contribution.
For that reason, measuring success only through order volume or GMV
would provide an incomplete view.

**Business objective:** Identify which promotions and operating cost
areas are putting pressure on contribution, then recommend ways to
improve promotion efficiency and sustainable profitability.

------------------------------------------------------------------------

## 3. Questions investigated

1.  What are the marketplace's delivered order volume, GMV, commission
    revenue and listed operating costs?
2.  Do customers offered promotions perform better than customers not
    offered promotions?
3.  Which promotion types show the largest difference in contribution
    per assigned customer?
4.  How much contribution remains after discounts, payment processing,
    shipping subsidies, return logistics and commission reversals?
5.  Which sellers are profitable, loss-making or have no fulfilled
    sales?
6.  How do contribution and return rates differ across product
    categories?
7.  Do discount totals reconcile between promotion usage and order-item
    records?

------------------------------------------------------------------------

## 4. Dataset overview

The project uses a **synthetic relational dataset** with 11 tables and
approximately **739,845 rows**.

  ----------------------------------------------------------------------------
                \# Table                              Rows Purpose in the
                                                           analysis
  ---------------- ---------------------- ---------------- -------------------
                 1 Customers                        30,000 Customer-level
                                                           reference data for
                                                           customer and
                                                           campaign analysis

                 2 Campaign_Assignments             30,000 Records the
                                                           campaign assignment
                                                           and
                                                           Treatment/Control
                                                           grouping

                 3 Order_Items                     220,000 Item-level sales
                                                           and discount
                                                           analysis

                 4 Orders                          100,000 Order-level
                                                           transaction and
                                                           fulfilment analysis

                 5 Products                          5,000 Product reference
                                                           data used for
                                                           category analysis

                 6 Promotion_Costs                     100 Campaign-level
                                                           media and operating
                                                           expenses

                 7 Promotion_Usage                   8,645 Records promotion
                                                           usage and
                                                           associated discount
                                                           amounts

                 8 Promotions                          100 Promotion and
                                                           campaign reference
                                                           information

                 9 Returns                          15,000 Returned-item
                                                           analysis and
                                                           return-related
                                                           measures

                10 Seller_Commissions              220,000 Seller commission
                                                           analysis

                11 Sellers                           1,000 Seller reference
                                                           data for seller
                                                           profitability
                                                           analysis

                   **Total**                   **739,845** 
  ----------------------------------------------------------------------------

**Note on the table descriptions:** These descriptions explain how each
table was used in the project. For exact column names, data types,
primary keys and foreign keys, use the SQL Server database schema as the
source of truth. Do not infer a column or relationship from a table name
alone.

### Experiment design

There are 100 campaigns. Each campaign has 300 assigned customers:

  ---------------------------------------------------------------------
  Group                     Customers per campaign Meaning
  -------------------- --------------------------- --------------------
  Treatment                                    150 Customers assigned
                                                   to receive the
                                                   campaign promotion

  Control                                      150 Customers assigned
                                                   to the comparison
                                                   group and not
                                                   offered that
                                                   promotion

  **Total**                                **300** 
  ---------------------------------------------------------------------

Across all campaigns:

  Group         Assigned customers
  ----------- --------------------
  Treatment                 15,000
  Control                   15,000
  **Total**             **30,000**

Each customer was assigned to one campaign. The analysis compares
outcomes between the two assigned groups.

------------------------------------------------------------------------

## 5. Tools and technologies

  ---------------------------------------------------------------------
  Tool                               How it was used
  ---------------------------------- ----------------------------------
  SQL Server 2022                    Data import, relational
                                     validation, joins, aggregations,
                                     business-rule checks and KPI
                                     calculations

  
                                     support

  Power BI                           Intended reporting and dashboard
                                     layer
  ---------------------------------------------------------------------

------------------------------------------------------------------------

## 6. Data preparation and cleaning

The MarketZone dataset was prepared as 11 related tables for analysis in SQL Server 2022. The recorded project work confirms that the tables were imported, their row counts were checked, relationships and business rules were investigated, and financial totals were reconciled.

### Confirmed preparation and handling

- Loaded the 11 relational dataset tables into the `MarketZone_Analytics` database in SQL Server 2022.
- Used the SQL Server database schema as the source of truth for table structure and relationships.
- Preserved the relational structure required for customer, campaign, order, item, product, seller, promotion, return and cost analysis.
- Checked imported table row counts against the dataset inventory.
- Retained identified exceptions for investigation instead of automatically deleting or changing them.

### Cleaning evidence and limitations

The available project record does not establish that missing values were imputed, duplicate business records were deleted, outliers were winsorised, category labels were standardised, or invalid dates were rewritten. These actions are not claimed as completed.

For a fully auditable cleaning log, each actual transformation should record the table and column, rows affected, rule applied, reason, and before-and-after counts. Do not add a cleaning operation to the project history unless it was actually performed and can be reproduced.

### Exception-handling principle

Exceptions were preserved and documented rather than silently corrected. Examples include refund exceptions, the unexplained ₹8.10 discount reconciliation difference, and financial fields on cancelled orders. Their details are covered in the validation and limitations sections.

---

## 7. Data validation approach

Before calculating business KPIs, the project included checks for:

-   Row counts across all 11 imported tables.
-   Primary-key uniqueness and key integrity.
-   Foreign-key relationships and orphan records.
-   Business-rule consistency for orders, items, promotions and returns.
-   Discount totals across promotion usage and order-item records.
-   Treatment/Control assignment structure.
-   Treatment of delivered and cancelled orders.

The project validation reported 13 foreign-key relationships and no
orphan records in the key relationship checks.

### Important exceptions and caveats

-   Some cancelled orders contain GMV, commission and processing-cost
    values. These were not treated as completed sales in the
    delivered-sales contribution analysis. Their accounting treatment
    requires confirmation.
-   Refund exceptions were retained for investigation rather than
    automatically classified as losses.
-   The discount reconciliation produced a small unexplained aggregate
    variance of ₹8.10. The cause was not confirmed.

------------------------------------------------------------------------

## 8. KPI definitions and calculation logic

  ---------------------------------------------------------------------
  KPI                                Definition used in this project
  ---------------------------------- ----------------------------------
  Delivered GMV                      Merchandise value associated with
                                     delivered sales, based on the
                                     project's delivered-order filter

  Commission revenue                 Commission earned by MarketZone on
                                     eligible delivered sales

  Order rate                         Customers who placed an order
                                     divided by assigned customers

  GMV per assigned customer          Group GMV divided by all customers
                                     assigned to that group

  Contribution per assigned customer Group operating contribution
                                     divided by all customers assigned
                                     to that group

  Seller operating contribution      Seller commission revenue less the
                                     specified seller-level operating
                                     costs

  Return rate                        Returned fulfilled items divided
                                     by fulfilled items, using the
                                     project's item-level calculation

  Preliminary marketplace            Delivered commission revenue less
  contribution                       commission reversals,
                                     platform-funded discounts,
                                     processing costs, shipping
                                     subsidies, return logistics and
                                     campaign expenses
  ---------------------------------------------------------------------

### Operating contribution formula

For the seller-level and Treatment/Control operating contribution
analysis:

`Operating contribution = Commission revenue − Commission reversals − Platform-funded discounts − Processing costs − Shipping subsidies − Return logistics costs`

For the preliminary marketplace contribution, campaign expenses were
also deducted:

`Preliminary contribution = Operating contribution − Campaign expenses`

**Important:** This is a contribution measure using the cost components
available in the dataset. It is not a complete income statement and
should not be called final net profit.

------------------------------------------------------------------------

## 9. Analysis performed

### 9.1 Overall marketplace performance

The analysis summarised delivered orders, delivered GMV, commission
revenue and the listed cost components. This established the
marketplace-level contribution picture before investigating individual
sellers, categories and promotions.

### 9.2 Promotion effectiveness: Treatment versus Control

Treatment customers were assigned to receive the promotion; Control
customers were not offered that promotion. The groups were compared
using:

-   Order rate
-   GMV and GMV per assigned customer
-   Commission revenue
-   Platform-funded discounts
-   Processing costs
-   Shipping subsidies
-   Return logistics
-   Commission reversals
-   Operating contribution per assigned customer

The comparison was performed overall and by promotion type. Campaign
expenses were analysed separately and were not included in the
Treatment/Control operating contribution figures below.

### 9.3 Seller profitability

Seller-level operating contribution was calculated using commission
revenue less platform-funded discounts, processing costs, shipping
subsidies, return logistics and commission reversals. Sellers were
classified as profitable, loss-making or having no fulfilled sales.

### 9.4 Category profitability and returns

Categories were compared using fulfilled item counts, GMV, commission,
listed costs, contribution per item and return rates. Return rates were
treated as indicators for investigation, not proof that returns alone
caused lower profitability.

### 9.5 Discount reconciliation

Promotion usage discount totals were compared with platform-funded and
seller-funded discount amounts recorded at order-item level.

------------------------------------------------------------------------

## 10. Key findings

### 10.1 Overall marketplace performance

  Component                                    Amount
  ------------------------------ --------------------
  Delivered commission revenue     **+₹83,86,367.27**
  Commission reversals                  −₹5,95,216.02
  Platform-funded discounts             −₹3,66,108.12
  Processing costs                      −₹8,83,602.27
  Shipping subsidies                   −₹25,95,860.00
  Return logistics                      −₹9,03,619.11
  Campaign expenses                    −₹28,40,783.43
  **Preliminary contribution**       **₹2,01,177.32**

MarketZone generated ₹83.86 lakh in delivered commission revenue. After
deducting the listed costs, the preliminary contribution was
approximately ₹2.01 lakh. This is a narrow contribution measure and not
final company profit.

### 10.2 Overall Treatment versus Control

  Metric                                              Control           Treatment
  ---------------------------------------- ------------------ -------------------
  Assigned customers                                   15,000              15,000
  Orders                                                3,967               3,928
  Order rate                                           23.43%              23.08%
  GMV                                           ₹34,05,112.89       ₹34,15,469.05
  GMV per assigned customer                           ₹227.01             ₹227.70
  Commission revenue                             ₹3,47,158.11        ₹3,31,590.88
  Platform-funded discounts                             ₹0.00        ₹3,66,108.12
  Processing costs                                 ₹36,955.81          ₹36,624.31
  Shipping subsidies                             ₹1,05,720.00        ₹1,08,490.00
  Return logistics                                 ₹39,686.93          ₹36,982.46
  Commission reversals                             ₹25,516.62          ₹24,895.84
  **Operating contribution**                 **₹1,39,278.75**   **−₹2,41,509.85**
  **Contribution per assigned customer**            **₹9.29**         **−₹16.10**

**Interpretation**

-   Treatment had 39 fewer orders than Control.
-   Treatment GMV was slightly higher, by approximately ₹10,356.
-   GMV per assigned customer was ₹0.69 higher in Treatment.
-   Treatment commission revenue was lower by ₹15,567.23.
-   Treatment operating contribution was negative, while Control
    contribution was positive.
-   Treatment contribution per assigned customer was ₹25.39 lower than
    Control.

Fewer orders can coexist with higher GMV when the value of purchases is
higher. The figures show the difference in outcomes; they do not, by
themselves, establish why average purchase value differed.

### 10.3 Promotion-type contribution comparison

  -----------------------------------------------------------------------
  Promotion type            Control          Treatment         Difference
                     contribution /     contribution /       (Treatment −
                           customer           customer           Control)
  -------------- ------------------ ------------------ ------------------
  Festival Offer             ₹10.93            −₹13.68            −₹24.61

  Flat Discount               ₹9.08            −₹30.58            −₹39.66

  Free Shipping               ₹7.41            −₹20.88            −₹28.29

  Percentage                  ₹9.45            −₹21.79            −₹31.24
  Discount                                             

  Seller Boost                ₹9.55              ₹6.43             −₹3.12
  -----------------------------------------------------------------------

All five promotion types had lower Treatment contribution per assigned
customer than Control. Flat Discount had the largest negative
difference. Seller Boost had the smallest negative difference; Treatment
contribution remained positive but was still below Control.

These results are directional. Statistical uncertainty should be
evaluated before claiming that the promotions caused the differences.

### 10.4 Seller profitability

  Seller classification     Number of sellers
  ----------------------- -------------------
  Profitable                              876
  Loss-making                             117
  No fulfilled sales                        7
  **Total**                         **1,000**

For the loss-making seller group, shipping subsidies and return
logistics together represented approximately 79% of the listed costs.
This makes those cost areas useful priorities for further seller-level
investigation. It does not prove they independently caused every
seller's loss.

### 10.5 Category and returns

  Metric                                             Result
  ------------------------------------------------ --------
  Overall returned fulfilled-item rate                7.10%
  Highest category return rate --- Toys               7.54%
  Lowest category return rate --- Home & Kitchen      6.86%

The category return-rate range was relatively narrow. Return rate should
therefore be considered with contribution per item, shipping costs and
return-related expenses rather than used as the only explanation for
category profitability.

### 10.6 Discount reconciliation

  Source                                                   Amount
  ------------------------------------------------ --------------
  Promotion_Usage total discounts                    ₹5,36,954.55
  Order_Items platform-funded discounts              ₹3,66,108.12
  Order_Items seller-funded discounts                ₹1,70,854.53
  Order_Items combined discounts                     ₹5,36,962.65
  **Difference (Promotion_Usage − Order_Items)**       **−₹8.10**

No individual item-level difference greater than ₹0.01 was found in the
comparison performed. The aggregate ₹8.10 difference remains unexplained
and should be documented for review rather than attributed to rounding
without evidence.

------------------------------------------------------------------------

## 11. Root-cause interpretation

The analysis highlighted several pressures on contribution:

1.  **Promotion economics:** Treatment contribution was lower than
    Control across all five promotion types.
2.  **Platform-funded discounts:** These costs reduced the contribution
    generated by Treatment customers.
3.  **Shipping support:** Shipping subsidies were a major
    marketplace-level cost.
4.  **Returns:** Return logistics and commission reversals reduced the
    contribution retained from sales.
5.  **Seller variation:** 117 sellers had negative seller-level
    operating contribution, showing that marketplace averages can hide
    seller-level issues.
6.  **Campaign spending:** Campaign media and operations expenses
    totalled ₹28.41 lakh and further reduced the preliminary
    contribution.

These are evidence-based profitability pressures and areas for
investigation. The analysis does not establish that one factor
independently caused a real-world decline in company profit.

------------------------------------------------------------------------

## 12. Recommendations

  -----------------------------------------------------------------------
  Finding / pressure      Recommended action      How to measure the
                                                  result
  ----------------------- ----------------------- -----------------------
  Treatment contribution  Evaluate promotions on  Contribution per
  below Control           incremental             assigned customer;
                          contribution, not GMV   Treatment-Control
                          or orders alone         difference

  Flat Discount has the   Review discount depth,  Contribution after
  largest negative        eligibility and funding discount; order rate;
  difference              before scaling          GMV/customer

  High shipping subsidy   Test minimum basket     Shipping subsidy per
  expense                 values, subsidy caps or delivered order;
                          eligibility rules       contribution/order

  Loss-making sellers     Review seller-level     Seller contribution;
                          shipping and return     cost per fulfilled item
                          costs with consistently 
                          loss-making sellers     

  Return-related costs    Investigate return      Return rate; return
                          reasons, product        logistics per item;
                          descriptions and        commission reversals
                          fulfilment issues       

  Campaign expenses       Track campaign spend    Campaign contribution
                          separately and allocate after campaign expense;
                          it consistently         spend per incremental
                                                  order

  ₹8.10 discount variance Reconcile source        Reconciliation
                          records and document    difference
                          the confirmed cause     
  -----------------------------------------------------------------------

Recommendations should be piloted and measured before being rolled out
across the marketplace.

------------------------------------------------------------------------

## 13. Limitations and assumptions

-   The dataset is synthetic and does not represent verified results
    from a real company.
-   Treatment/Control findings are directional. Statistical
    significance, confidence intervals and power checks have not been
    established in the reported figures.
-   Each individual campaign has 150 Treatment and 150 Control
    customers, so campaign-level estimates may be noisy.
-   Operating contribution includes only the specified cost components
    and is not final net profit.
-   Campaign expenses were excluded from the Treatment/Control operating
    contribution comparison and analysed separately.
-   The exact funding split for Shared-funded discounts is not
    available.
-   Some cancelled-order records contain GMV, commission and cost
    values; their accounting treatment needs confirmation.
-   The ₹8.10 aggregate discount variance remains unexplained.
-   Refund exceptions should be assessed against the intended business
    policy before being classified as errors or losses.

------------------------------------------------------------------------
