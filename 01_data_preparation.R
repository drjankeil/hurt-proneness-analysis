############################################################

# INFO
# Project: Hurt-proneness analyses
# Public source-code edition; authorship metadata withheld pending review
# Research questions:
#   1) Age and gender differences in hurt-proneness
#   2) Differences between maltreated and non-maltreated groups

####################### PREPROCESSING ######################

## ---- Setup -----------------------------------------------------------
# Improve readability of numerical output
options(scipen = 999)

format_p <- function(p) {
  ifelse(
    p < .001,
    "< .001",
    sub("^0", "", sprintf("%.3f", p))
  )
}
italic_symbols <- c("t", "U", "z", "F", "r", "W", "p", "M", "SD", "SE", "n", "N","Mdn")

# Load required packages
library(psych)
library(dplyr)
library(ggplot2)
library(readxl)
library(car)
library(mediation)
library(Hmisc)
library(irr)
library(patchwork)
library(flextable)
library(officer)
library(broom)
library(tidyr)
library(stringr)
library(magrittr)

# ----------------------------------------------------------------------
# -------------------------- DATA PREP ---------------------------------
# ----------------------------------------------------------------------

## ---- Data import -----------------------------------------------------

# Input locations and neutral-column mapping are supplied by an external private config.
# data_dir and input_files are supplied by the external private configuration.
stopifnot(dir.exists(data_dir), length(input_files) == 7L)

a   <- read_excel(file.path(data_dir, input_files[["main"]]))
mi1 <- read_excel(file.path(data_dir, input_files[["mi1"]]))
mi2 <- read_excel(file.path(data_dir, input_files[["mi2"]]))
mi3 <- read_excel(file.path(data_dir, input_files[["mi3"]]))
mc1 <- read_excel(file.path(data_dir, input_files[["mc1"]]))
mc3 <- read_excel(file.path(data_dir, input_files[["mc3"]]))
ci3 <- read_excel(file.path(data_dir, input_files[["ci3"]]))

# Optional restricted schema adapter. Public analyses use neutral column names.
# Authorized users with original exports may supply column_rename_map in a
# local, Git-ignored config_local.R. Never publish that mapping.
if (exists("column_rename_map", inherits = TRUE)) {
  stopifnot(is.character(column_rename_map), !is.null(names(column_rename_map)),
            !anyDuplicated(unname(column_rename_map)))
  apply_private_schema <- function(df) {
    current <- names(df)
    idx <- match(current, names(column_rename_map), nomatch = 0L)
    replace <- idx > 0L
    current[replace] <- unname(column_rename_map[idx[replace]])
    if (anyDuplicated(current)) stop("Schema mapping generates duplicate column names.")
    names(df) <- current
    df
  }
  a   <- apply_private_schema(a)
  mi1 <- apply_private_schema(mi1)
  mi2 <- apply_private_schema(mi2)
  mi3 <- apply_private_schema(mi3)
  mc1 <- apply_private_schema(mc1)
  mc3 <- apply_private_schema(mc3)
  ci3 <- apply_private_schema(ci3)
  rm(apply_private_schema)
}
# Missing columns will fail in dplyr::select() below.


## ---- Prepare maltreatment datasets ----------------------------------

# Keep only ID and maltreatment status variables
mi1 <- dplyr::select(mi1, source_1_participant_id,  source_1_maltreatment_status)
mi2 <- dplyr::select(mi2, source_2_participant_id, source_2_maltreatment_status)
mi3 <- dplyr::select(mi3, source_3_participant_id, source_3_maltreatment_status)

mc1 <- dplyr::select(mc1, source_4_participant_id,  source_4_maltreatment_status)
mc3 <- dplyr::select(mc3, source_5_participant_id, source_5_maltreatment_status)

ci3 <- dplyr::select(ci3, source_6_participant_id, source_6_maltreatment_status)


# Harmonize ID variable name across datasets
mi1 <- dplyr::rename(mi1, participant_id = source_1_participant_id)
mi2 <- dplyr::rename(mi2, participant_id = source_2_participant_id)
mi3 <- dplyr::rename(mi3, participant_id = source_3_participant_id)

mc1 <- dplyr::rename(mc1, participant_id = source_4_participant_id)
mc3 <- dplyr::rename(mc3, participant_id = source_5_participant_id)

ci3 <- dplyr::rename(ci3, participant_id = source_6_participant_id)
a   <- dplyr::rename(a,   participant_id = main_participant_id)

## ---- Check IDs before merging ---------------------------------------

id_data <- list(
  a   = a,
  mi1 = mi1,
  mi2 = mi2,
  mi3 = mi3,
  mc1 = mc1,
  mc3 = mc3,
  ci3 = ci3
)

# Check whether each dataset contains one row per participant
id_check <- do.call(
  rbind,
  lapply(names(id_data), function(dataset_name) {
    
    x <- id_data[[dataset_name]]
    
    data.frame(
      dataset         = dataset_name,
      n_rows           = nrow(x),
      n_unique_ids     = dplyr::n_distinct(x$participant_id, na.rm = TRUE),
      n_missing_ids    = sum(is.na(x$participant_id)),
      n_duplicate_rows = sum(
        duplicated(x$participant_id) & !is.na(x$participant_id)
      )
    )
  })
)

id_check

## ---- Check whether mi1 covers all relevant participants ------------

main_ids <- a %>%
  filter(!is.na(participant_id)) %>%
  distinct(participant_id)

mi1_ids <- mi1 %>%
  filter(!is.na(participant_id)) %>%
  distinct(participant_id)

other_status_ids <- dplyr::bind_rows(
  mi2 %>%
    dplyr::filter(!is.na(source_2_maltreatment_status)) %>%
    dplyr::select(participant_id),
  
  mi3 %>%
    dplyr::filter(!is.na(source_3_maltreatment_status)) %>%
    dplyr::select(participant_id),
  
  mc1 %>%
    dplyr::filter(!is.na(source_4_maltreatment_status)) %>%
    dplyr::select(participant_id),
  
  mc3 %>%
    dplyr::filter(!is.na(source_5_maltreatment_status)) %>%
    dplyr::select(participant_id),
  
  ci3 %>%
    dplyr::filter(!is.na(source_6_maltreatment_status)) %>%
    dplyr::select(participant_id)
) %>%
  dplyr::distinct(participant_id)

main_without_mi1 <- dplyr::anti_join(
  main_ids,
  mi1_ids,
  by = "participant_id"
)

main_without_mi1_but_other_status <- dplyr::semi_join(
  main_without_mi1,
  other_status_ids,
  by = "participant_id"
)

c(
  n_main_ids = nrow(main_ids),
  n_main_ids_not_in_mi1 = nrow(main_without_mi1),
  n_not_in_mi1_but_with_other_maltreatment_status =
    nrow(main_without_mi1_but_other_status)
)

status_values <- list(
  mi1 = table(mi1$source_1_maltreatment_status, useNA = "ifany"),
  mi2 = table(mi2$source_2_maltreatment_status, useNA = "ifany"),
  mi3 = table(mi3$source_3_maltreatment_status, useNA = "ifany"),
  mc1 = table(mc1$source_4_maltreatment_status, useNA = "ifany"),
  mc3 = table(mc3$source_5_maltreatment_status, useNA = "ifany"),
  ci3 = table(ci3$source_6_maltreatment_status, useNA = "ifany")
)

status_values


## ---- Merge maltreatment information ---------------------------------

h <- a |>
  dplyr::left_join(mi1, by = "participant_id") |>
  dplyr::left_join(mi2, by = "participant_id") |>
  dplyr::left_join(mi3, by = "participant_id") |>
  dplyr::left_join(mc1, by = "participant_id") |>
  dplyr::left_join(mc3, by = "participant_id") |>
  dplyr::left_join(ci3, by = "participant_id")

# No rows should be lost or duplicated during the merge
stopifnot(nrow(h) == nrow(a))
stopifnot(dplyr::n_distinct(h$participant_id) == nrow(h))

# Remove temporary objects
rm(mc1, mc3, mi1, mi2, mi3, ci3, a, id_check, id_data,main_without_mi1,main_without_mi1_but_other_status,mi1_ids,other_status_ids,status_values,main_ids)

## ---- Create maltreatment group variable ----------------------------

mal_vars <- c(
  "source_1_maltreatment_status",
  "source_2_maltreatment_status",
  "source_3_maltreatment_status",
  "source_6_maltreatment_status",
  "source_4_maltreatment_status",
  "source_5_maltreatment_status"
)

# Ensure that all variables exist
stopifnot(all(mal_vars %in% names(h)))

# Count observed status indicators (six sources).
n_measured <- rowSums(!is.na(h[mal_vars]))

# Number of positive maltreatment assessments
n_mal <- rowSums(h[mal_vars] == 1, na.rm = TRUE)

# One or more positive source indicators classify a participant as maltreated.
h$MAL <- dplyr::case_when(
  n_measured == 0 ~ NA_character_,
  n_mal > 0       ~ "maltreated",
  TRUE            ~ "non-maltreated"
)

h$MAL <- factor(
  h$MAL,
  levels = c("non-maltreated", "maltreated")
)

# Distribution before exclusion
table(h$MAL, useNA = "ifany")

h <- h[!is.na(h$MAL), ]

nrow(h)
table(h$MAL)

rm(mal_vars,n_mal,n_measured)


## ---- SDQ item renaming ----------------------------------------------
h <- dplyr::rename(h,
                   sconsid  = sdq_youth_01,
                   srestles = sdq_youth_02,
                   ssomatic = sdq_youth_03,
                   sshares  = sdq_youth_04,
                   stantrum = sdq_youth_05,
                   sloner   = sdq_youth_06,
                   sobeys   = sdq_youth_07,
                   sworries = sdq_youth_08,
                   scaring  = sdq_youth_09,
                   sfidgety = sdq_youth_10,
                   sfriend  = sdq_youth_11,
                   sfights  = sdq_youth_12,
                   sunhappy = sdq_youth_13,
                   spopular = sdq_youth_14,
                   sdistrac = sdq_youth_15,
                   sclingy  = sdq_youth_16,
                   skind    = sdq_youth_17,
                   slies    = sdq_youth_18,
                   sbullied = sdq_youth_19,
                   shelpout = sdq_youth_20,
                   sreflect = sdq_youth_21,
                   ssteals  = sdq_youth_22,
                   soldbest = sdq_youth_23,
                   safraid  = sdq_youth_24,
                   sattends = sdq_youth_25
)

## ---- Reverse-coded SDQ items ----------------------------------------

rev_fun <- function(x) dplyr::recode(x, `0` = 2, `1` = 1, `2` = 0, .default = NA_real_)

h <- h %>%
  mutate(
    robeys   = rev_fun(sobeys),
    rreflect = rev_fun(sreflect),
    rattends = rev_fun(sattends),
    rfriend  = rev_fun(sfriend),
    rpopular = rev_fun(spopular)
  )

## ---- SDQ scale scoring function -------------------------------------

score_sdq <- function(data, items, max_na = 2) {
  n_na  <- rowSums(is.na(data[items]))
  score <- rowMeans(data[items], na.rm = TRUE)
  score[n_na > max_na] <- NA
  floor(score * 5 + 0.5)  # SDQ convention (0–10 scale)
}

## ---- Compute SDQ subscales ------------------------------------------

h$semotion <- score_sdq(h, c("ssomatic","sworries","sunhappy","sclingy","safraid"))
h$sconduct <- score_sdq(h, c("stantrum","robeys","sfights","slies","ssteals"))
h$shyper   <- score_sdq(h, c("srestles","sfidgety","sdistrac","rreflect","rattends"))
h$speer    <- score_sdq(h, c("sloner","rfriend","rpopular","sbullied","soldbest"))
h$sprosoc  <- score_sdq(h, c("sconsid","sshares","scaring","skind","shelpout"))

# Total difficulties score
h$sebdtot <- h$semotion + h$sconduct + h$shyper + h$speer

## ---- SDQ primary caregiver items renaming -----------------------------------

h <- dplyr::rename(h,
                   pconsid  = sdq_caregiver_01,
                   prestles = sdq_caregiver_02,
                   psomatic = sdq_caregiver_03,
                   pshares  = sdq_caregiver_04,
                   ptantrum = sdq_caregiver_05,
                   ploner   = sdq_caregiver_06,
                   pobeys   = sdq_caregiver_07,
                   pworries = sdq_caregiver_08,
                   pcaring  = sdq_caregiver_09,
                   pfidgety = sdq_caregiver_10,
                   pfriend  = sdq_caregiver_11,
                   pfights  = sdq_caregiver_12,
                   punhappy = sdq_caregiver_13,
                   ppopular = sdq_caregiver_14,
                   pdistrac = sdq_caregiver_15,
                   pclingy  = sdq_caregiver_16,
                   pkind    = sdq_caregiver_17,
                   plies    = sdq_caregiver_18,
                   pbullied = sdq_caregiver_19,
                   phelpout = sdq_caregiver_20,
                   preflect = sdq_caregiver_21,
                   psteals  = sdq_caregiver_22,
                   poldbest = sdq_caregiver_23,
                   pafraid  = sdq_caregiver_24,
                   pattends = sdq_caregiver_25
)

## ---- Reverse-coded primary caregiver SDQ items --------------------------------

h <- h %>%
  mutate(
    qobeys   = rev_fun(pobeys),
    qreflect = rev_fun(preflect),
    qattends = rev_fun(pattends),
    qfriend  = rev_fun(pfriend),
    qpopular = rev_fun(ppopular)
  )

## ---- Compute primary caregiver SDQ subscales --------------------------------



# Apply the shared SDQ scoring function defined above.

# Compute primary caregiver subscales
h$pemotion <- score_sdq(h, c("psomatic","pworries","punhappy","pclingy","pafraid"))
h$pconduct <- score_sdq(h, c("ptantrum","qobeys","pfights","plies","psteals"))
h$phyper   <- score_sdq(h, c("prestles","pfidgety","pdistrac","qreflect","qattends"))
h$ppeer    <- score_sdq(h, c("ploner","qfriend","qpopular","pbullied","poldbest"))
h$pprosoc  <- score_sdq(h, c("pconsid","pshares","pcaring","pkind","phelpout"))

# Total difficulties score first caregiver
h$pebdtot <- h$pemotion + h$pconduct + h$phyper + h$ppeer

## ---- Secondary caregiver SDQ: scored for checks, not included in outcome ----
h <- dplyr::rename(h,
                   p2consid  = sdq_second_caregiver_01,
                   p2restles = sdq_second_caregiver_02,
                   p2somatic = sdq_second_caregiver_03,
                   p2shares  = sdq_second_caregiver_04,
                   p2tantrum = sdq_second_caregiver_05,
                   p2loner   = sdq_second_caregiver_06,
                   p2obeys   = sdq_second_caregiver_07,
                   p2worries = sdq_second_caregiver_08,
                   p2caring  = sdq_second_caregiver_09,
                   p2fidgety = sdq_second_caregiver_10,
                   p2friend  = sdq_second_caregiver_11,
                   p2fights  = sdq_second_caregiver_12,
                   p2unhappy = sdq_second_caregiver_13,
                   p2popular = sdq_second_caregiver_14,
                   p2distrac = sdq_second_caregiver_15,
                   p2clingy  = sdq_second_caregiver_16,
                   p2kind    = sdq_second_caregiver_17,
                   p2lies    = sdq_second_caregiver_18,
                   p2bullied = sdq_second_caregiver_19,
                   p2helpout = sdq_second_caregiver_20,
                   p2reflect = sdq_second_caregiver_21,
                   p2steals  = sdq_second_caregiver_22,
                   p2oldbest = sdq_second_caregiver_23,
                   p2afraid  = sdq_second_caregiver_24,
                   p2attends = sdq_second_caregiver_25)


## ---- Reverse-coded secondary caregiver SDQ items --------------------------------

h <- h %>%
  mutate(
    q2obeys   = rev_fun(p2obeys),
    q2reflect = rev_fun(p2reflect),
    q2attends = rev_fun(p2attends),
    q2friend  = rev_fun(p2friend),
    q2popular = rev_fun(p2popular)
  )

## ---- Compute secondary caregiver SDQ subscales ------------------------------

# Apply the shared SDQ scoring function defined above.

# Compute secondary caregiver subscales
h$p2emotion <- score_sdq(h, c("p2somatic","p2worries","p2unhappy","p2clingy","p2afraid"))
h$p2conduct <- score_sdq(h, c("p2tantrum","q2obeys","p2fights","p2lies","p2steals"))
h$p2hyper   <- score_sdq(h, c("p2restles","p2fidgety","p2distrac","q2reflect","q2attends"))
h$p2peer    <- score_sdq(h, c("p2loner","q2friend","q2popular","p2bullied","p2oldbest"))
h$p2prosoc  <- score_sdq(h, c("p2consid","p2shares","p2caring","p2kind","p2helpout"))

# Total difficulties score secondary caregiver
h$p2ebdtot <- h$p2emotion + h$p2conduct + h$p2hyper + h$p2peer

## ---- SDQ cutoff classification --------------------------------------

# Define subscale cutoffs
child_cutoffs <- c(semotion = 5, sconduct = 4, shyper = 7, speer = 4)
caregiver1_cutoffs <- c(pemotion = 5, pconduct = 4, phyper = 7, ppeer = 4)
caregiver2_cutoffs <- c(p2emotion = 5, p2conduct = 4, p2hyper = 7, p2peer = 4)

# Child SDQ cutoff: "belastet" if any subscale exceeds threshold
h <- h %>%
  mutate(
    s_sdq_cutoff = ifelse(
      semotion >= child_cutoffs["semotion"] |
        sconduct >= child_cutoffs["sconduct"] |
        shyper   >= child_cutoffs["shyper"] |
        speer    >= child_cutoffs["speer"],
      "belastet", "nicht belastet"
    ),
    p_sdq_cutoff = ifelse(
      pemotion >= caregiver1_cutoffs["pemotion"] |
        pconduct >= caregiver1_cutoffs["pconduct"] |
        phyper   >= caregiver1_cutoffs["phyper"] |
        ppeer    >= caregiver1_cutoffs["ppeer"],
      "belastet", "nicht belastet"
    ),
    p2_sdq_cutoff = ifelse(
      p2emotion >= caregiver2_cutoffs["p2emotion"] |
        p2conduct >= caregiver2_cutoffs["p2conduct"] |
        p2hyper   >= caregiver2_cutoffs["p2hyper"] |
        p2peer    >= caregiver2_cutoffs["p2peer"],
      "belastet", "nicht belastet"
    )
  )

# Convert to factor with clear reference
h$s_sdq_cutoff <- factor(h$s_sdq_cutoff, levels = c("nicht belastet", "belastet"))
h$p_sdq_cutoff <- factor(h$p_sdq_cutoff, levels = c("nicht belastet", "belastet"))
h$p2_sdq_cutoff <- factor(h$p2_sdq_cutoff, levels = c("nicht belastet", "belastet"))

# Check distribution
table(h$s_sdq_cutoff)
table(h$p_sdq_cutoff)
table(h$p2_sdq_cutoff)

## ---- Reverse-coded items for Hurt-Proneness scale -------------------

# Reverse items: 6 - original score
rev_items <- c("hurt_item_03", "hurt_item_04", "hurt_item_06", "hurt_item_07")
for (item in rev_items) {
  h[[paste0(item, "r")]] <- 6 - h[[item]]
}

## ---- Compute Hurt-Proneness individual score -----------------------------

hp_items <- c(
  "hurt_item_01",
  "hurt_item_02",
  "hurt_item_03r",
  "hurt_item_04r",
  "hurt_item_05",
  "hurt_item_06r",
  "hurt_item_07r"
)


## ---- Select hurt-affect items ---------------------------------------

panas_items <- c(
  "hurt_affect_item_01",
  "hurt_affect_item_02",
  "hurt_affect_item_03",
  "hurt_affect_item_04"
)

## ---- Gender ----------------------------------------------------------

## Check gender coding 

class(h$reported_gender_code)

table(
  h$reported_gender_code,
  useNA = "ifany"
)

h <- h %>%
  mutate(
    gender = case_when(
      reported_gender_code == 1 ~ "MALE",
      reported_gender_code == 2 ~ "FEMALE",
      TRUE                       ~ NA_character_
    ),
    gender = factor(
      gender,
      levels = c("MALE", "FEMALE")
    )
  )

table(h$gender)

## ---- Age -------------------------------------------------------------

# Convert birth variable to Date
h$geb <- as.Date(paste0(h$birth_year_month, "01"), format = "%Y%m%d")

# Completion date
h$fill_date <- as.Date(h$assessment_date)
table(is.na(h$assessment_date))

# Compute precise age in years
h$age <- as.numeric(difftime(h$fill_date, h$geb, units = "days") / 365.25)  

# Age in completed years for grouped descriptive displays
h$age_y <- floor(h$age)

# Check distributions
table(h$age_y)
table(is.na(h$age_y))

# Center age at 18 years for interpretable regression coefficients
h <- h %>%
  mutate(
    age_c = age - 18
  )


## ---- Education ------------------------------------------------------

h <- h %>%
  mutate(
    education = case_when(
      caregiver_education_code == 4             ~ "higher",
      caregiver_education_code %in% c(0, 1, 2, 3) ~ "below_higher",
      TRUE                              ~ NA_character_
    ),
    
    # Higher school-leaving qualification as reference
    education = factor(
      education,
      levels = c("higher", "below_higher")
    )
  )

## ---- Check missingness for key hurt proneness scale items -------------------

# Combine all items to check
hp_items    <- c("hurt_item_01", "hurt_item_02", "hurt_item_03r",
                 "hurt_item_04r", "hurt_item_05", "hurt_item_06r",
                 "hurt_item_07r")

panas_items <- c("hurt_affect_item_01", "hurt_affect_item_02",
                 "hurt_affect_item_03", "hurt_affect_item_04")

# Function to report non-missing counts
missing_summary <- function(items) {
  sapply(items, function(x) table(!is.na(h[[x]])))
}

# Hurt-Proneness items
missing_summary(hp_items)["TRUE", ]

# PANAS items
missing_summary(panas_items)["TRUE", ]

## ---- Require at least 9 of 11 hurt-proneness items -------------------

all_items <- c(
  "hurt_item_01", "hurt_item_02", "hurt_item_03r", "hurt_item_04r",
  "hurt_item_05", "hurt_item_06r", "hurt_item_07r",
  "hurt_affect_item_01", "hurt_affect_item_02", 
  "hurt_affect_item_03", "hurt_affect_item_04"
)

# Number of valid items contributing to the combined score
h$hps_n_valid <- rowSums(!is.na(h[all_items]))

# Overall distribution
table(h$hps_n_valid, useNA = "ifany")

# Distribution by maltreatment status
table(
  h$MAL,
  h$hps_n_valid,
  useNA = "ifany"
)

# Relevant cases under the current criterion
table(h$hps_n_valid[h$hps_n_valid >= 9])

item_ranges <- data.frame(
  item = all_items,
  minimum = sapply(h[all_items], min, na.rm = TRUE),
  maximum = sapply(h[all_items], max, na.rm = TRUE)
)

item_ranges


## ---- Create final hurt-proneness composite -------------------------

hf <- h %>%
  mutate(
    # Number of valid responses among the 11 items
    hps_n_valid = rowSums(
      !is.na(across(all_of(all_items)))
    ),
    
    # Prorated 11-item sum (observed-item mean times 11); require >= 9 valid items.
    hps_comb = ifelse(
      hps_n_valid >= 9,
      rowMeans(
        across(all_of(all_items)),
        na.rm = TRUE
      ) * length(all_items),
      NA_real_
    )
  ) %>%
  filter(!is.na(hps_comb))

table(is.na(hf$hps_comb))
nrow(hf)
table(hf$MAL)
table(hf$hps_n_valid)

# Compare corrected and previously calculated scores
hf %>%
  mutate(
    old_unprorated_score = rowSums(
      across(all_of(all_items)),
      na.rm = TRUE
    ),
    correction = hps_comb - old_unprorated_score
  ) %>%
  filter(hps_n_valid < 11) %>%
  dplyr::select(
    MAL,
    hps_n_valid,
    old_unprorated_score,
    hps_comb,
    correction
  )

## ---- Create maltreatment subsamples --------------------------------

h_nonmal <- hf %>%
  filter(MAL == "non-maltreated")

h_mal <- hf %>%
  filter(MAL == "maltreated")

# Verify group assignment
stopifnot(all(h_nonmal$MAL == "non-maltreated"))
stopifnot(all(h_mal$MAL == "maltreated"))

table(h_nonmal$MAL)
table(h_mal$MAL)

## ---- Compute final SDQ psychopathology variable -------------------

sdq_items <- c(
  "semotion", "sconduct", "shyper", "speer",
  "pemotion", "pconduct", "phyper", "ppeer"
)  # The outcome uses youth and first caregiver only; second caregiver is excluded.

sdq_self_vars <- c(
  "semotion", "sconduct", "shyper", "speer"
)

sdq_parent_vars <- c(
  "pemotion", "pconduct", "phyper", "ppeer"
)

sdq_parent2_vars <- c(
  "p2emotion", "p2conduct", "p2hyper", "p2peer"
)

hf <- hf %>%
  mutate(
    n_sdq_self = rowSums(
      !is.na(across(all_of(sdq_self_vars)))
    ),
    
    n_sdq_parent = rowSums(
      !is.na(across(all_of(sdq_parent_vars)))
    ),
    
    n_sdq_parent2 = rowSums(
      !is.na(across(all_of(sdq_parent2_vars)))
    ),
    
    sdq_pattern = case_when(
      n_sdq_self == 4 & n_sdq_parent == 4 ~
        "both complete",
      
      n_sdq_self == 4 & n_sdq_parent < 4 ~
        "self complete; parent incomplete",
      
      n_sdq_self < 4 & n_sdq_parent == 4 ~
        "parent complete; self incomplete",
      
      n_sdq_self + n_sdq_parent >= 4 ~
        "mixed partial reports",
      
      TRUE ~
        "fewer than 4 subscales"
    )
  )

## ---- Compute multi-informant SDQ composite -------------------------

compute_sdq_ges <- function(df, items) {
  
  stopifnot(length(items) == 8)
  stopifnot(all(items %in% names(df)))
  
  # Mean across four youth- and four caregiver-reported
  # problem subscales; requires all eight subscale scores
  rowMeans(
    df[, items],
    na.rm = FALSE
  )
}

# Full sample
h$sdq_ges  <- compute_sdq_ges(h, sdq_items)

# Filtered HP sample
hf$sdq_ges <- compute_sdq_ges(hf, sdq_items)

# Non-maltreated participants
h_nonmal$sdq_ges <- compute_sdq_ges(h_nonmal, sdq_items)

# Maltreated participants
h_mal$sdq_ges <- compute_sdq_ges(h_mal, sdq_items)

# Check missingness
table(is.na(hf$sdq_ges))
table(is.na(h_nonmal$sdq_ges))
table(is.na(h_mal$sdq_ges))

table(
  hf$MAL,
  is.na(hf$sdq_ges)
)

range(hf$sdq_ges, na.rm = TRUE)

model_vars <- c(
  "hps_comb",
  "MAL",
  "age",
  "gender",
  "caregiver_education_code",
  "sdq_ges"
)

hf_model_sdq <- hf[
  complete.cases(hf[model_vars]),
]

nrow(hf_model_sdq)
table(hf_model_sdq$MAL)

rm(caregiver1_cutoffs,caregiver2_cutoffs,child_cutoffs,hp_items,item,panas_items,rev_items,sdq_items,missing_summary,rev_fun,score_sdq)

## ---- Check SDQ report completeness ----------------------------------

table(
  hf$n_sdq_self,
  hf$n_sdq_parent,
  useNA = "ifany"
)

table(
  hf$MAL,
  hf$sdq_pattern,
  useNA = "ifany"
)

table(
  hf$n_sdq_parent2,
  useNA = "ifany"
)

c(
  n_hps_sample = nrow(hf),
  
  current_sdq_eligible =
    sum(hf$n_sdq_self + hf$n_sdq_parent >= 4),
  
  self_complete =
    sum(hf$n_sdq_self == 4),
  
  parent_complete =
    sum(hf$n_sdq_parent == 4),
  
  both_complete =
    sum(hf$n_sdq_self == 4 & hf$n_sdq_parent == 4),
  
  secondary_parent_complete =
    sum(hf$n_sdq_parent2 == 4)
)

model_vars <- c(
  "hps_comb",
  "MAL",
  "age",
  "gender",
  "caregiver_education_code",
  "sdq_ges"
)

# Missingness of all model variables
colSums(is.na(hf[model_vars]))

## ---- Define analysis samples ---------------------------------------

# Sample for analyses with hurt proneness as outcome
hps_model_vars <- c(
  "hps_comb",
  "MAL",
  "age_c",
  "gender",
  "education"
)

hf_model <- hf %>%
  filter(
    if_all(
      all_of(hps_model_vars),
      ~ !is.na(.x)
    )
  )

# Sample for analyses involving the SDQ and for the mediation analysis
sdq_model_vars <- c(
  hps_model_vars,
  "sdq_ges"
)

hf_model_sdq <- hf %>%
  filter(
    if_all(
      all_of(sdq_model_vars),
      ~ !is.na(.x)
    )
  )

# The SDQ sample must be a subset of the HPS model sample
stopifnot(
  all(hf_model_sdq$participant_id %in% hf_model$participant_id)
)

c(
  n_hps_eligible = nrow(hf),
  n_hps_model = nrow(hf_model),
  n_sdq_model = nrow(hf_model_sdq)
)

table(hf_model$MAL, useNA = "ifany")
table(hf_model_sdq$MAL, useNA = "ifany")



# ------------------------------------------------------------------------
# -------------------------- METHOD SECTION ------------------------------
# ------------------------------------------------------------------------

## ---- SDQ reliability analysis (Cronbach's alpha) -------------------

# Subscales at current timepoint
sdq_subscales <- c(
  "semotion", "sconduct", "shyper", "speer",
  "pemotion", "pconduct", "phyper", "ppeer"
)

psych::alpha(hf[, sdq_subscales])

# # Total scores
# sdq_totals <- c("sebdtot", "pebdtot")
# psych::alpha(hf[, sdq_totals])

## ---- SDQ composite reliability -------------------------------------

sdq_subscales <- c(
  "semotion", "sconduct", "shyper", "speer",
  "pemotion", "pconduct", "phyper", "ppeer"
)

# Only participants contributing all eight subscales
sdq_alpha_data <- hf[
  !is.na(hf$sdq_ges),
  sdq_subscales
]

stopifnot(nrow(sdq_alpha_data) == 234)
stopifnot(!anyNA(sdq_alpha_data))

sdq_alpha <- psych::alpha(
  sdq_alpha_data,
  check.keys = FALSE
)

sdq_alpha$total
sdq_alpha$feldt
range(sdq_alpha$alpha.drop$raw_alpha, na.rm = TRUE)
## ---- Hurt-Proneness Scale reliability (Cronbach's alpha) -------------------

## ---- Hurt-proneness composite reliability --------------------------

hps_alpha_data <- hf[
  complete.cases(hf[, all_items]),
  all_items
]

nrow(hps_alpha_data)

hps_alpha <- psych::alpha(
  hps_alpha_data,
  check.keys = FALSE
)

hps_alpha$total
hps_alpha$feldt
range(hps_alpha$alpha.drop$raw_alpha, na.rm = TRUE)

# Clean up
rm(all_items)




