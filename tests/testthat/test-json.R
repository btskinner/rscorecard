context("convert_json_to_tibble")

## fake JSON strings -----------------------------

## single-level (institution) data
json_single <- '{
  "metadata": {
    "total": 2,
    "page": 0,
    "per_page": 100
  },
  "results": [
    {
      "id": 100654,
      "school.name": "Alabama A & M University",
      "school.state": "AL",
      "2013.student.size": 4051
    },
    {
      "id": 100663,
      "school.name": "University of Alabama at Birmingham",
      "school.state": "AL",
      "2013.student.size": 11502
    }
  ]
}'

## nested (program) data
json_nested <- '{
  "metadata": {
    "total": 2,
    "page": 0,
    "per_page": 100
  },
  "results": [
    {
      "id": 100654,
      "school.name": "Alabama A & M University",
      "latest.programs.cip_4_digit": [
        {
          "code": "1101",
          "title": "Computer and Information Sciences, General.",
          "credential": {
            "level": 3,
            "title": "Bachelor\u0027s Degree"
          },
          "counts": {
            "ipeds_awards1": 15
          }
        },
        {
          "code": "1401",
          "title": "Engineering, General.",
          "credential": {
            "level": 3,
            "title": "Bachelor\u0027s Degree"
          },
          "counts": {
            "ipeds_awards1": 22
          }
        }
      ]
    },
    {
      "id": 100663,
      "school.name": "University of Alabama at Birmingham",
      "latest.programs.cip_4_digit": [
        {
          "code": "5138",
          "title": "Registered Nursing, Nursing Administration, Nursing Research and Clinical Nursing.",
          "credential": {
            "level": 2,
            "title": "Associate\u0027s Degree"
          },
          "counts": {
            "ipeds_awards1": null
          }
        }
      ]
    }
  ]
}'

## nested (program) data with an empty program list
json_nested_empty <- '{
  "metadata": {
    "total": 2,
    "page": 0,
    "per_page": 100
  },
  "results": [
    {
      "id": 100654,
      "latest.programs.cip_4_digit": [
        {
          "code": "1101",
          "title": "Computer and Information Sciences, General."
        }
      ]
    },
    {
      "id": 100663,
      "latest.programs.cip_4_digit": []
    }
  ]
}'

## tests -----------------------------------------

test_that("Converts single-level JSON to tibble", {
  out <- convert_json_to_tibble(json_single)

  df1 <- tibble::tibble(
    "id" = c(100654L, 100663L),
    "school.name" = c("Alabama A & M University",
                      "University of Alabama at Birmingham"),
    "school.state" = c("AL", "AL"),
    "2013.student.size" = c(4051L, 11502L)
  )

  expect_type(out, "list")
  expect_named(out, c("df", "df_nrow"))
  expect_s3_class(out[["df"]], "tbl_df")
  expect_identical(out[["df"]], df1)
  expect_identical(out[["df_nrow"]], 2L)
})

test_that("Converts nested program JSON to tibble", {
  out <- convert_json_to_tibble(json_nested)

  df1 <- tibble::tibble(
    "id" = c(100654L, 100654L, 100663L),
    "school.name" = c("Alabama A & M University",
                      "Alabama A & M University",
                      "University of Alabama at Birmingham"),
    "latest.programs.cip_4_digit.code" = c("1101", "1401", "5138"),
    "latest.programs.cip_4_digit.title" = c(
      "Computer and Information Sciences, General.",
      "Engineering, General.",
      "Registered Nursing, Nursing Administration, Nursing Research and Clinical Nursing."
    ),
    "latest.programs.cip_4_digit.credential.level" = c("3", "3", "2"),
    "latest.programs.cip_4_digit.credential.title" = c(
      "Bachelor's Degree",
      "Bachelor's Degree",
      "Associate's Degree"
    ),
    "latest.programs.cip_4_digit.counts.ipeds_awards1" = c("15", "22", NA_character_)
  )

  expect_type(out, "list")
  expect_named(out, c("df", "df_nrow"))
  expect_s3_class(out[["df"]], "tbl_df")
  expect_identical(out[["df"]], df1)
  expect_identical(out[["df_nrow"]], 2L)
})

test_that("Converts nested JSON with empty program array to tibble", {
  out <- convert_json_to_tibble(json_nested_empty)

  df1 <- tibble::tibble(
    "id" = c(100654L, 100663L),
    "latest.programs.cip_4_digit.code" = c("1101", NA_character_),
    "latest.programs.cip_4_digit.title" = c(
      "Computer and Information Sciences, General.",
      NA_character_
    )
  )

  expect_type(out, "list")
  expect_named(out, c("df", "df_nrow"))
  expect_s3_class(out[["df"]], "tbl_df")
  expect_identical(out[["df"]], df1)
  expect_identical(out[["df_nrow"]], 2L)
})
