install.packages("RPostgres")
install.packages(c(
  "tidyverse",
  "readxl",
  "wbstats",
  "DBI",
  "RPostgres",
  "dbplyr",
  "here",
  "knitr",
  "rmarkdown"
)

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


crsp_daily_query <- tbl(wrds, in_schema("crsp", "dsf")) |>
  
  select(cusip, permno, date, bidlo, askhi, prc) |>
  
  filter(
    
    date >= "2020-01-01",
    
    date <= "2025-01-01",
    
  ) |>
  
  arrange(permno, date)

crsp_daily <- crsp_daily_query |>
  
  collect()

funda_query <- tbl(wrds, in_schema("comp", "funda")) |>
  
  filter(
    
    tic == "IBM",
    
    datafmt == "STD",
    
    consol == "C",
    
    indfmt == "INDL"
    
  ) |>
  
  select(gvkey, datadate, tic, conm, at, lt)

secm_query <- tbl(wrds, in_schema("comp", "secm")) |>
  
  select(gvkey, datadate, prccm, cshoq)

ibm_query <- funda_query |>
  
  inner_join(secm_query, by = c("gvkey", "datadate")) |>
  
  arrange(datadate)

ibm_data <- ibm_query |>
  
  collect()

ibm_data
write_csv(crsp_daily, "crsp_daily_2020_2025.csv")

write_csv(crsp_daily_2, "crsp_daily_2020_2025_2.csv")

