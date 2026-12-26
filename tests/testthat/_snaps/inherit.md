# unknown configuration warns and uses the default (#59)

    Code
      value <- config::get("color", config = "developmnt")
    Condition
      Warning:
      Unknown configuration 'developmnt', using 'default'.
      config.yml defines: default, development, test, production, dynamic, assigned, assigned_error, error.

