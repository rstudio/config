
#' Read configuration values. Always use as `config::get()`.
#'
#' Read from the currently active configuration, retrieving either a
#' single named value or all values as a list.
#'
#' For additional details see <https://rstudio.github.io/config/>.
#'
#' @section Warning - Do not attach the package using library(config):
#'
#' We strongly recommend you use `config::get()` rather than attaching the
#' package using `library(config)`.
#'
#' In fact, we strongly recommend you never use `library(config)`.
#'
#' The underlying reason is that the `get()` and `merge()` functions in
#' `{config}` will mask these functions with the same names in base R.
#'
#' @param value Name of value (`NULL` to read all values). If you request a
#'   single value, R expressions in other values aren't evaluated.
#'
#' @param config Name of configuration to read from. Defaults to
#'   the value of the `R_CONFIG_ACTIVE` environment variable
#'   ("default" if the variable does not exist). If the configuration isn't
#'   defined in the file, the default configuration is used, with a warning.
#'
#' @param file Configuration file to read from. Defaults to the value of the
#'   `R_CONFIG_FILE` environment variable. If that isn't set, each directory is
#'   checked for `"config.yml"` and then `"config.yaml"`, starting with the
#'   working directory, and the nearest file is used. If you specify a file and
#'   it isn't found, parent directories are searched for a file of the same
#'   name.
#'
#' @param use_parent `TRUE` to scan parent directories for
#'   configuration files if the specified config file isn't found.
#'
#' @return The requested configuration value (or all values as
#'   a list of `NULL` is passed for `value`).
#'
#' @return A list, or vector, corresponding to the contents of the config file.
#'
#' @seealso [is_active()], [merge()]
#'
#' @example inst/examples/example_get.R
#'
#' @export
get <- function(value = NULL,
                config = Sys.getenv("R_CONFIG_ACTIVE", "default"),
                file = Sys.getenv("R_CONFIG_FILE", "config.yml"),
                use_parent = TRUE) {

  # find the file (scan parent directories above if need be)
  default_file <- missing(file) &&
    is.na(Sys.getenv("R_CONFIG_FILE", unset = NA_character_))
  if (default_file) {
    candidates <- c("config.yml", "config.yaml")
    search_dir <- "."
  } else {
    file <- normalizePath(file, mustWork = FALSE)
    candidates <- basename(file)
    search_dir <- dirname(file)
  }

  file <- find_config_file(candidates, search_dir, use_parent)

  # check for file existence
  if (is.null(file)) {
    stop("Config file ", paste(candidates, collapse = " or "),
         " not found in current working directory",
         ifelse(use_parent, " or parent directories", ""))
  }

  # load the yaml
  config_yaml <- yaml::yaml.load_file(
    file,
    eval.expr = FALSE,
    handlers = list(expr = function(x) {
      # print(x)
      parse(text = x)
    }),
    readLines.warn = FALSE
  )
  config_yaml <- simplify_numeric(config_yaml)

  # get the default config (required)
  default_config <- config_yaml[["default"]]
  if (is.null(default_config))
    stop("You must provide a default configuration.")

  # get the value and check for / validate inheritance
  do_get <- function(config, inherited = c()) {

    # error if the requested config is already in our inheritance chain
    if (config %in% inherited[-1])
      stop("Configuration ", config, " inherits from itself!", call. = FALSE)

    # get the requested config
    active_config <- config_yaml[[config]]
    # if (config == "shinyapps") browser()
    if (!is.null(active_config$inherits)) {
      inh <- active_config$inherits
      if (is.expression(active_config$inherits)) {}
      active_config$inherits <- eval(inh, envir = baseenv())
    }

    # if it isn't the default configuration then see if it inherits from
    # another configuration. if it does then resolve and merge with it,
    if (!identical(config, "default")) {
      for (cfg in active_config$inherits) {
        if (!cfg %in% names(config_yaml)) {
          warn_unknown_config(
            sprintf("Configuration '%s' inherits from unknown configuration '%s'", config, cfg),
            config_yaml,
            file
          )
        }
        active_config <- merge_lists(do_get(cfg, c(cfg, inherited)),
                                     active_config)
      }
    }

    # return the config
    active_config
  }

  if (!config %in% names(config_yaml)) {
    warn_unknown_config(
      sprintf("Unknown configuration '%s', using 'default'", config),
      config_yaml,
      file
    )
  }

  # merge the specified configuration with the default configuration
  active_config <- merge_lists(default_config, do_get(config))

  # check whether any expressions need to be evaluated recursively

  eval_issues <- list()
  eval_env = new.env(parent = baseenv())
  eval_fun <- function(expr, envir) {
    tryCatch(
      eval(expr, envir = envir),
      error = function(e) {
        eval_issues <<- append(
          eval_issues,
          paste(deparse(e$call), e$message, sep = ": ")
        )
        NULL
      })
  }
  eval_recursively <- function(x, level = 1) {
    is_expr <- vapply(x, is.expression, logical(1))
    is_list <- vapply(x, is.list, logical(1))

    if (level == 1) {
      eval_env <- list2env(x[!is_expr & !is_list], envir = eval_env)

      # expressions can't refer to each other, so skip any that weren't requested
      if (is.character(value)) {
        requested <- names(x) %in% value[1]
        is_expr <- is_expr & requested
        is_list <- is_list & requested
      }
    }
    x[is_expr & !is_list] <- lapply(x[is_expr & !is_list], eval_fun, envir = eval_env)
    x[is_list] <- lapply(x[is_list], eval_recursively, level = level + 1)
    x
  }

  active_config <- eval_recursively(active_config)

  if (length(eval_issues)) {
    msg <- paste("Attempt to assign nested list value from expression.",
                 "Only directly assigned values can be used in expressions.",
                 ngettext(length(eval_issues), "Original Error:\n",
                          "Original Errors:\n"),
                 sep = "\n")
    stop(msg, paste("* ", eval_issues, collapse = "\n"), call. = TRUE)
  }

  # return either the entire config or a requested value
  if (!is.null(value))
    active_config[[value]]
  else
    structure(
      active_config,
      config = config,
      file = file,
      class = c("config", class(active_config))
    )

}

find_config_file <- function(candidates, dir, use_parent) {
  candidates <- candidates[nzchar(candidates)]
  if (!length(candidates)) {
    return(NULL)
  }

  dir <- normalizePath(dir, mustWork = FALSE)
  repeat {
    for (candidate in candidates) {
      path <- file.path(dir, candidate)
      if (file.exists(path) && !dir.exists(path)) {
        return(normalizePath(path, mustWork = FALSE))
      }
    }

    if (!use_parent) {
      break
    }

    parent_dir <- normalizePath(dirname(dir), mustWork = FALSE)
    if (dir == parent_dir) {
      break
    }

    dir <- parent_dir
  }

  NULL
}

warn_unknown_config <- function(problem, config_yaml, file) {
  warning(
    problem, ".\n",
    basename(file), " defines: ", paste(names(config_yaml), collapse = ", "), ".",
    call. = FALSE
  )
}

# yaml returns a sequence that mixes integers and decimals as a list
simplify_numeric <- function(x) {
  if (!is.list(x)) {
    return(x)
  }
  is_number <- vapply(x, function(el) is.numeric(el) && length(el) == 1, logical(1))
  if (length(x) > 0 && is.null(names(x)) && all(is_number)) {
    return(as.numeric(unlist(x)))
  }
  x[] <- lapply(x, simplify_numeric)
  x
}

#' @export
print.config <- function(x, ...) {
  attr(x, "config") <- NULL
  attr(x, "file") <- NULL
  class(x) <- class(x)[-1]
  NextMethod(x)
}

