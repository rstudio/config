# Inheritance and R expressions

## Defaults and inheritance

The `default` configuration provides a set of values to use when no
named configuration is active. Other configurations automatically
inherit all `default` values so need only define values specialized for
that configuration.

For example, in this configuration the `production` configuration
doesn’t specify a value for `trials` so it will be read from the
`default` configuration:

config.yml

``` yaml
default:
  trials: 5
  dataset: "data-sampled.csv"
  
production:
  dataset: "data.csv"
```

R

``` r

config::get(config = "production")
#> $trials
#> [1] 5
#> 
#> $dataset
#> [1] "data.csv"
```

All configurations automatically inherit from the `default`
configuration. Configurations can also inherit from one or more other
named configurations. For example, in this file the `production`
configuration inherits from the `test` configuration:

config.yml

``` yaml
default:
  trials: 5
  dataset: "data-sampled.csv"

test:
  trials: 30
  dataset: "data-test.csv"
  
production:
  inherits: test
  dataset: "data.csv"
```

R

``` r

config::get(config = "production")
#> $trials
#> [1] 30
#> 
#> $inherits
#> [1] "test"
#> 
#> $dataset
#> [1] "data.csv"
```

To inherit from more than one configuration, use a list,
e.g. `inherits: [test, shared]`. If several of them define the same
value, the one listed **first** is used. Values in the configuration
itself always take precedence over inherited values.

If `inherits` names a configuration that isn’t defined in the file,
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
gives a warning.

### How nested values and sequences are combined

Nested values are merged by name, so a configuration only needs to
define the ones that differ. Sequences have no names to match, so they
are replaced as a whole. For example:

config.yml

``` yaml
default:
  database:
    host: "localhost"
    port: 5432
  regions: ["north", "south"]

production:
  database:
    host: "db.example.com"
  regions: ["east"]
```

In the `production` configuration, `port` is inherited, but `regions`
contains only `"east"`:

R

``` r

str(config::get("database", config = "production"))
#> List of 2
#>  $ port: int 5432
#>  $ host: chr "db.example.com"
config::get("regions", config = "production")
#> [1] "east"
```

## Using R code inside the yaml file

You can execute R code within configuration files by prefacing values
with `!expr`. This could be useful in cases where you want to base
configuration values on environment variables, R options, or even other
config files. For example:

config.yml

``` yaml
default:
  cores: 2
  debug: true
  server: "localhost:5555"
   
production:
  cores: !expr getOption("mc.cores")
  debug: !expr Sys.getenv("ENABLE_DEBUG") == "1"
  server: !expr config::get("server", file = "etc/server-config.yml", config = "default")
```

The default result:

R

``` r

config::get("server")
#> [1] "localhost:5555"
```

The production result is read from a second file, which only has a
`default` configuration:

server-config.yml

``` r

cat(readLines("etc/server-config.yml"), sep = "\n")
#> default:
#>   server: "production.example.com"
```

R

``` r

config::get("server", config = "production")
#> [1] "production.example.com"
```

The nested call uses `config = "default"` because it would otherwise
look for the active configuration in `server-config.yml`, and warn if it
isn’t defined there.

### Keeping secrets out of the file

Don’t store passwords, tokens or other secrets in `config.yml`,
especially if you commit it to version control. Instead, set them as
environment variables and read them with `!expr`:

config.yml

``` yaml
default:
  user: "app"
  password: !expr Sys.getenv("DB_PASSWORD")
```

An expression can also call a function from an installed package,
e.g. to read a secret from a credential store:

config.yml

``` yaml
default:
  password: !expr keyring::key_get("my-database")
```

### Choosing what to inherit from

The `inherits` value can also be an expression. For example, this lets
an environment variable determine which configuration `production`
inherits from:

config.yml

``` yaml
default:
  trials: 5

small:
  trials: 10

large:
  trials: 100

production:
  inherits: !expr Sys.getenv("CONFIG_SIZE", "small")
  dataset: "data.csv"
```

R

``` r

config::get("trials", config = "production")
#> [1] 10
```

Unlike other expressions, an `inherits` expression can’t refer to values
in the configuration file.

### Referencing other values

You can use other values from the configuration inside R code, so long
as they are at the top level and aren’t expressions themselves.

config.yml

``` yaml
default:
  file: "data.csv"

test:
  data_dir: "test/out"
  dataset: !expr file.path(data_dir, file)
  
production:
  data_dir: "production/out"
  dataset: !expr file.path(data_dir, file)
```

R

``` r

config::get("dataset", config = "test")
#> [1] "test/out/data.csv"
```

R

``` r

config::get(config = "production")
#> $file
#> [1] "data.csv"
#> 
#> $data_dir
#> [1] "production/out"
#> 
#> $dataset
#> [1] "production/out/data.csv"
```

## Limitations of using R expressions

The ability to use R expressions gives substantial flexibility to allow
configurations to depend on environment variables, files and other
information that’s available in the target environment.

However, keep in mind these limitations:

- An R expression can only refer to top-level values. It can’t refer to
  a nested value by name, even one next to it in the same section.
- An R expression can not refer to another R expression.

Expressions are evaluated after inheritance is resolved, so they use the
values of the requested configuration. For example, an expression in
`default` uses a value from `production` if you request the `production`
configuration. The order of values in the file doesn’t matter.

If an expression violates these limitations,
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
usually throws an error because the name isn’t found. However, if an
object with the same name exists in base R, e.g. `date`, the expression
uses that object instead, so avoid such names for computed values.

If you request a single value, e.g. `config::get("dataset")`, only the
expressions in that value are evaluated. If you call
[`config::get()`](https://rstudio.github.io/config/reference/get.md)
without a value, all expressions in the active configuration are
evaluated.

As an example, let’s say you want to construct a configuration that
computes a location based on a filename and a folder.

### A valid example

If both `filename` and `folder` are constant (i.e. not computed
expressions) this works:

config.yml

``` yaml
default:
  filename: "trials.csv"
  folder: "some/path"
  location: !expr file.path(folder, filename)
```

R

``` r

config::get("location")
#> [1] "some/path/trials.csv"
```

### An invalid example

However, if `folder` is also a computed value, then `location` can not
be computed and this throws an error:

config.yml

``` yaml
default:
  filename: "trials.csv"
  folder: !expr c("some/path")
  location: !expr file.path(folder, filename)
```

R

``` r

config::get("location")
#> Error in `config::get()`:
#> ! Attempt to assign nested list value from expression.
#> Only directly assigned values can be used in expressions.
#> Original Error:
#> *  eval(expr, envir = envir): object 'folder' not found
```
