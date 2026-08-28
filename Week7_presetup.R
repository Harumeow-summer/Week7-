library(tidyverse)

library(DBI)

library(dbplyr)

library(here)

library(RPostgres)

wrds <- dbConnect(Postgres(),
                  
                  host='wrds-pgdata.wharton.upenn.edu',
                  
                  port=9737,
                  
                  dbname='wrds',
                  
                  sslmode='require',
                  
                  user='harusummer')

# Collect daily security data from CRSP

# SLV  = PERMNO 91202

# GLD  = PERMNO 90448

# BITO = PERMNO 22150

# IBIT = PERMNO 24702

query <- "

SELECT

    permno,

    date,

    prc,

    ret,

    vol,

    shrout

FROM crsp.dsf

WHERE permno IN (91202, 90448, 22150, 24702)

  AND date BETWEEN '2006-01-01' AND '2026-08-28'

ORDER BY permno, date

"

# Run the query and import the results into R

etf_data <- dbGetQuery(wrds, query)


# Perform basic checks on the collected data

head(etf_data)

str(etf_data)

table(etf_data$permno)

range(etf_data$date)

# Create the data folder if it does not already exist

dir.create("data", showWarnings = FALSE)

# Save the raw data as a CSV file

write_csv(
  
  etf_data,
  
  "data/crsp_etf_daily_raw.csv",
  
  na = ""
  
)

