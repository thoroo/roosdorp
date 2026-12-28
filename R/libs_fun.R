# 'install_libs' based on stackoverflow user 4125693; 2017-06-20

#' Install from a list of packages
#'
#' `install_libs()` checks for packages (user input or pre-determined packages;
#'   see below) and ask for permission to install if any are missing.
#'
#' @param lib Package names or predefined package sets. Defaults to `"all"` sets.
#'
#' @details
#' "base"   - General-purpose packages and those improving quality of life in R programming
#'
#' "data"   - Packages focused on data manipulation and interaction
#'
#' "viz"    - Visualization focused packages
#'
#' "epi"    - Packages for epidemiological data handling
#'
#' "stat"   - Statistical analysis and testing packages
#'
#' "model"  - Modeling and machine learning packages
#'
#' "report" - Packages for reporting and documentation
#'
#' "shiny"  - Shiny web application related packages
#'
#' "bench"  - Performance analysis and benchmarking packages
#'
#' "dev"    - Development tools and utilities
#'
#' @return NULL
#'
#' @export
install_libs <- function(lib = "all") {

  base::stopifnot('lib must be character vector' = base::is.character(lib))

  lib_names <- resolve_libs(lib)
  install_lib_names <- setdiff(lib_names, rownames(utils::installed.packages()))

  if (length(install_lib_names) == 0L) {
    return(message("All packages already installed!"))
  }

  libs_msg <- paste0(
    "Install missing packages: ",
    paste(install_lib_names, collapse = ", "),
    "?"
  )
  if (isTRUE(utils::askYesNo(libs_msg, default = FALSE))) {
    utils::install.packages(install_lib_names)
  }

  invisible(NULL)
}

#' Uninstalls packages from a pre-determined set
#' @param lib Default NULL; Must explicitly state which set of packages
#'
#' See `install_libs()` for further information.
#'
#' @export
remove_libs <- function(lib) {
  is_lib_null(lib)
  lib_names <- extract_libs(lib)

  # Find the indices of the packages that are installed
  installed_indices <- base::which(lib_names %in% utils::installed.packages())
  # Extract the names of the installed packages
  installed_libs <- lib_names[installed_indices]
  # Count the number of packages to be removed
  n_libs <- length(installed_libs)

  for (package in installed_libs) {
    utils::remove.packages(package)
  }

  message(paste("Removed", n_libs, "libraries."))

  base::invisible(lib)
}

#' Load packages from a pre-determined set.
#'
#' @param lib Package names or predefined package sets. See `install_libs()` for the available sets.
#'
#' @export
load_libs <- function(lib) {
  handle_libs(lib, method = "load")
}

#' Unloads packages from a pre-determined set.
#'
#' @param lib Package names or predefined package sets. See `install_libs()` for the available sets.
#'
#' @export
unload_libs <- function(lib) {
  handle_libs(lib, method = "unload")
}

#' Retrieves and prints what the packages are in the pre-determined sets as a character vector
#'
#' @param group Default 'all'; Group name of pre-determined sets of packages
#'
#' @export
print_libs <- function(group = 'all') {
  return(print(extract_libs(group)))
}

# Helper functions ------------------------------------------------------------

#' Function to handle input and either load or unload packages
#'
#' @param lib Package names or predefined package sets
#' @param method Whether to load or unload packages
#'
#' @noRd
handle_libs <- function(lib, method) {
  is_lib_null(lib)

  for (package in unique(resolve_libs(lib))) {
    if (method == "load") {
      require(package, character.only = TRUE)
    } else {
      package_env <- paste0("package:", package)
      if (package_env %in% search()) {
        detach(package_env, character.only = TRUE)
      }
    }
  }
}

#' Resolve a vector of package names or predefined package sets
#'
#' @noRd
resolve_libs <- function(lib) {
  if (all(lib %in% c("all", names(packages)))) extract_libs(lib)
  else lib
}

#' Function to extract package names from a pre-determined set of data
#'
#' @param lib Package set names
#'
#' @noRd
extract_libs <- function(lib) {
  if ("all" %in% lib) lib <- names(packages)
  unlist(packages[lib], use.names = FALSE)
}

#' Function that terminates parent function if lib is NULL
#'
#' @param lib Package names or predefined package sets
#'
#' @noRd
is_lib_null <- function(lib) {
  if (is.null(lib)) {
    stop("'lib' must not be null")
  }
}
