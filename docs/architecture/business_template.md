# No Limit Cars: Business Template

Used cars sales, the biggest used-car dealer in North America.

# Business Description

## Business background

Used cars market is one of the biggest branch of the gross national income. Every day Americans purchase hundreds used cars. The No Limits Cars is one of the biggest dealer of used cars. It consists of ten [used-car lot](https://www.diki.pl/slownik-angielskiego?q=used-car+lot)s that are located In United States of America, Canada and Mexico. In each of these lots every day are sold big number of used cars. Every lot gives possibility to buy a car online – through a website. A clients may pay for the cars in different ways: cash, check, credit card, debit card, installments and money transfer. Of course maintaining such big company is connected with large flow of money.

## Problems because of poor data management

In big companies, where in every day there are a lot of transactions, all data should be consistent. Incorrect collected data can provide bed conclusions. That situation can cause misunderstanding of the situation of a company. If we want to recognize some trends, we need to analyze the data from different approaches. Well maintained data helps to receive helpful and valuable information. Of course we need to remember about historical data. Information from historical data are very important, because they help to get conclusion and improve some branches of the company.

## Benefits from implementing a Data Warehouse

A storing all data in a consistent form from different sources may cause problems. Data Warehouse is a place, where all data from different sources is brought together. In the next step all the data is organized and prepared to processing. That form of storing data is convenient and easy to maintain. The Data Warehouse enables to storing historical data, which is very important by comparing results from different time slots. Data in the Data Warehouse are protected.

The main goal of an implementation a data warehouse is to support making business decision. Generating reports from a data that is stored in a data warehouse is easier and faster.

## DATASETS Description

First dataset contains information about sales made through online purchase. It includes several information about customers, employees, sales methods and description of products.

Product information:

brand: brand of sold car

car_modell: model of brand

car_year: year of production

Sales information:

date_of_transaction: date of car transaction

Id: id of transaction

Price: price of car

reduction_percent: percent of reduction

Income: income made on transaction

Customers information:

customer_name_and_surname: customer name and surname

customer_country: country of customer

customer_state: state of customer

customer_postal_code: postal code

customer_city: city of customer

customer_street_name: street of customer

customer_building_number: building number

customer_telephone_number: telephone of customer

customer_email: email of customer

Employee information:

employee_id: id of employee

employee: name of employee

Payments and channels methods:

sales_channel: type of sales channel

Payment: method of payment

Dealer information:

car_dealer_name: name of car dealer

Second datasets describes features and details about offline sales.

Product information:

`<field name missing in source .docx>`: brand of sold car

`<field name missing in source .docx>`: model of brand

`<field name missing in source .docx>`: year of production

Sales information:

`<field name missing in source .docx>`: date of car transaction

Id: id of transaction

`<field name missing in source .docx>`: price of car

Customers information:

`<field name missing in source .docx>`: customer name and surname

`<field name missing in source .docx>`: country of customer

`<field name missing in source .docx>`: state of customer

`<field name missing in source .docx>`: postal code

`<field name missing in source .docx>`: city of customer

`<field name missing in source .docx>`: street of customer

`<field name missing in source .docx>`: building number

`<field name missing in source .docx>`: telephone of customer

`<field name missing in source .docx>`: email of customer

Sales person information:

id of salesperson

salesperson: name of salesperson

Payments and channels methods:

`<field name missing in source .docx>`: type of sales channel

`<field name missing in source .docx>`: method of payment

Dealer information:

carDealerName: name of car dealer

Both datasets provide us information about sales and costs measures, both contain date, id and unit price of sold car. Dataset with offline purchases describes commission rate and earned commission, on the other hand online transactions provides us data about reduction of a price and income made on transaction. Datasets differ in mentioned sales measurements and with the name of employee specified for transaction (salesperson in offline dataset, employee in online dataset).

## GRAIN / DIM / FACT

### Dimensional Design Process

#### Business process

Our business process is car retail, containing information about cars and their customers. Our objective is to make different sources datasets ready for analysis and supporting business decisions.

#### Grain

Grain is the level of atomicity and specifity of our data. In case of our datasets, transaction grain fact table is the best choice since we use timestamps as a dates of sale and our business problem does not require complex periodic spans of time, it means single row in fact table is one transaction of car. It allows us to describe single rows as precisely as we can, keeping all details stored in data. Also flexibility given by transaction grain is a big advantage for future changes and needs.

#### Dimensions

Dimensions provide us complex information about facts. They describe single rows and help filter data.

#### Facts

Fact tables should describe all numerical measurements related to level of our grain. In our example it contains date and id of transaction, price, commissions, reductions of price and other facts. They contain foreign keys to dimension tables too.

### Table descriptions:

#### FCT_SALES_DD

| Column name           | Description                                                                  | Data Type |
|-----------------------|------------------------------------------------------------------------------|-----------|
| SALE_ID (PK)          | Generated id of transaction                                                  | Int       |
| TRANSACTION_SRC_ID    | Natural id of transaction                                                    | Int       |
| REDUCTION_PERCENT     | Percent of reduction of sale, in offline transactions equals 0               | Numeric   |
| COMMISSION_RATE       | Percent of commission for on-site purchases, in online transactions equals 0 | Numeric   |
| COMMISION_EARNED      | Commission earned                                                            | Numeric   |
| INCOME                | Income based on price and reduction                                          | Numeric   |
| TRANSACTION_DT (FK)   | Date of transaction, foreign key for time dimension                          | Date      |
| CUSTOMER_SURR_ID (FK) | Surrogate key of customer                                                    | Int       |
| EMPLOYEE_SURR_ID (FK) | Surrogate key of employee or salesperson                                     | Int       |
| PAYMENT_SURR_ID (FK)  | Surrogate key for payments and sales channel dimension                       | Int       |
| DEALER_SURR_ID (FK)   | Surrogate key for dealer                                                     | Int       |
| CAR_SURR_ID (FK)      | Surrogate key for car dimension                                              | Int       |
| SOURCE_SYSTEM         | Origin system of added row                                                   | Text      |
| SOURCE_ENTITY         | Entity origin of added row                                                   | Text      |
| TA_INSERT_DT          | Date of inserted row                                                         | Date      |
| TA_UPDATE_DT          | Date of update of row                                                        | Date      |

#### DIM_TIME_DAY

Date dimension table contains all useful information about date of transaction.

| Column name         | Description                        | Data Type |
|---------------------|------------------------------------|-----------|
| TRANSACTION_DT (PK) | Date of transaction                | Date      |
| DAY_OF_WEEK_NUMBER  | Number of a day in week            | Int       |
| DAY_OF_WEEK_DESC    | Name of a day                      | Text      |
| WEEKEND_FLAG        | Boolean for weekend or not weekend | bool      |
| WEEK_NUMBER         | Number of week in year             | Int       |
| DAY_OF_MONTH_NUMBER | Number of a day in month           | Int       |
| MONTH_VALUE         | Number of month                    | Int       |
| MONTH_DESC          | Name of month                      | Text      |
| QUARTER_VALUE       | Number of quarter                  | Int       |
| QUARTER_DESC        | Name of quarter                    | Text      |
| YEAR_VALUE          | Number of year                     | Int       |

#### DIM_CUSTOMERS_SCD

Customer dimension tell us all values describing customers

| Column name              | Description                                 | Data Type |
|--------------------------|---------------------------------------------|-----------|
| CUSTOMER_SURR_ID (PK)    | Surrogate key of customer                   | Int       |
| CUSTOMER_SRC_ID          | Build of unique values for row              | Text      |
| CUSTOMER_COUNTRY         | Country of customer                         | Text      |
| CUSTOMER_STATE           | Residential State of customer               | Text      |
| CUSTOMER_POSTAL_CODE     | Postal code of customer                     | Text      |
| CUSTOMER_CITY            | Residential city of customer                | Text      |
| CUSTOMER_STREET_NAME     | Customer\`s home street                     | Text      |
| CUSTOMER_BUILDING_NUMBER | Customer\`s home building number            | Text      |
| CUSTOMER_TELEPHONE       | Customer\`s telephone                       | Text      |
| CUSTOMER_EMAIL           | Email of customer                           | Text      |
| CUSTOMER_NAME_SURNAME    | Name of customer                            | Text      |
| IS_ACTIVE                | Flag for changing dimensions, validates row | Date      |
| START_DT                 | Date from when value was/is active          | Date      |
| END_DT                   | Date to when value was/will be active       | Date      |
| SOURCE_SYSTEM            | Origin system of added row                  | Text      |
| SOURCE_ENTITY            | Entity origin of added row                  | Text      |
| TA_INSERT_DT             | Date of inserted row                        | Date      |
| TA_UPDATE_DT             | Date of update of row                       | Date      |

#### 

#### DIM_CARS

Car dimension tell us all values describing cars

| Column name      | Description                                                    | Data Type |
|------------------|----------------------------------------------------------------|-----------|
| CAR_SURR_ID (PK) | Surrogate key of car                                           | Int       |
| CAR_SRC_ID       | Built from brand, model, year and price to tag each unique car | text      |
| CAR_BRAND        | Brand of a car                                                 | Text      |
| CAR_MODEL        | Model of a car                                                 | Text      |
| CAR_YEAR         | Year of car production                                         | Int       |
| PRICE            | Unit price of car                                              | Numeric   |
| SOURCE_SYSTEM    | Origin system of added row                                     | Text      |
| SOURCE_ENTITY    | Entity origin of added row                                     | Text      |
| TA_INSERT_DT     | Date of inserted row                                           | Date      |
| TA_UPDATE_DT     | Date of update of row                                          | Date      |

#### DIM_EMPLOYEES_SCD

This dimension describes employees/salesperson

| Column name             | Description                                 | Data Type |
|-------------------------|---------------------------------------------|-----------|
| EMPLOYEE_SURR_ID (PK)   | Surrogate key of employee                   | Int       |
| EMPLOYEE\_*SRC_ID (NK)* | Source id of employee                       | Int       |
| EMPLOYEE_NAME_SURNAME   | Name of employee                            | Text      |
| IS_ACTIVE               | Flag for changing dimensions, validates row | Date      |
| START_DT                | Date from when value was/is active          | Date      |
| END_DT                  | Date to when value was/will be active       | Date      |
| SOURCE_SYSTEM           | Origin system of added row                  | Text      |
| SOURCE_ENTITY           | Entity origin of added row                  | Text      |
| TA_INSERT_DT            | Date of inserted row                        | Date      |
| TA_UPDATE_DT            | Date of update of row                       | Date      |

#### 

#### DIM_PAYMENTS

Dimension that describes specified payment method and channel of sales

| Column name          | Description                  | Data Type |
|----------------------|------------------------------|-----------|
| PAYMENT_SURR_ID (PK) | Surrogate key of payment     | Int       |
| PAYMENT_SRC_ID       | Source id of payment         | Text      |
| PAYMENT_METHOD_NAME  | Method of payment            | Text      |
| SALES_CHANNEL        | Description of sales channel | Text      |
| SOURCE_SYSTEM        | Origin system of added row   | Text      |
| SOURCE_ENTITY        | Entity origin of added row   | Text      |
| TA_INSERT_DT         | Date of inserted row         | Date      |
| TA_UPDATE_DT         | Date of update of row        | Date      |

#### DIM_DEALERS_SCD

Dimension provides information about car dealer

| Column name         | Description                | Data Type |
|---------------------|----------------------------|-----------|
| DEALER_SURR_ID (PK) | Surrogate key of dealer    | Int       |
| DEALER_SRC_ID       | Source id of dealer        | Text      |
| DEALER_NAME         | Name of car dealer         | Text      |
| SOURCE_SYSTEM       | Origin system of added row | Text      |
| SOURCE_ENTITY       | Entity origin of added row | Text      |
| TA_INSERT_DT        | Date of inserted row       | Date      |
| TA_UPDATE_DT        | Date of update of row      | Date      |

# Business Layer 3NF

**BL_3NF** contains tables with normalized data in 3NF. It is centered around Sales table, containing all transactions measure data and foreign keys to each entity table, descripting transactions. Entity tables are designed using SCD2 rules allowing track data edition over time, only exceptions are sales table and payment table, where possibility of changing data in time is unlikely. Additionally each table provides information about origin sources in form of source triplet, allowing us to track original source of data.

Business layer 3NF contains tables: CE_SALES, CE_CUSTOMERS_SCD, CE_EMPLOYEES_SCD, CE_CARS_SCD, CE_MODELS, CE_BRANDS, CE_DEALERS_SCD, CE_PAYMENTS, CE_ADDRESS, CE_POSTAL_CODE, CE_CITIES, CE_STATES, CE_COUNTRIES.

# Business Layer Dimensional Model

Presented below schema of dimensional model was based on 3NF model. Its main difference is that dimensional model contains time dimension, designed with proper hierarchy of time series. As in previous example tables are created with SCD2 and source triplet rules.

Dimensional model contains: FCT_SALES_DD, DIM_CUSTOMERS_SCD, DIM_EMPLOYEES_SCD, DIM_CARS_SCD, DIM_DEALERS_SCD, DIM_PAYMENTS.

FCT_SALES_DD has a role of fact table in this schema, suffix DD means that each new row is measured in time precision of a single day. Except natural key (in this case transaction ID), date and all surrogate keys, connecting other dimension to fact table, fact table contains measures like:

- Reduction percent

- Commission rate

- Commission earned

- Income

Since income and commission earned are provided by sources of data, it is unnecessary to calculate those values again.

Time dimension was already created and populated with attached script:

data_dim_script.sql (placed in the same directory)

# Logical Scheme

# Data Flow

Better quality images are uploaded to catalog.

# Fact Table Partitioning Strategy
