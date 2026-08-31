# Shells and Git Repo

## Problem 1

The evaluation strategy needs an alias-expansion step before Bash searches for the first word on `PATH`. When the first unquoted command word is an alias name, Bash replaces it with the alias value and reads the replacement as command text again. Thus, `hello` becomes `echo hello world`; Bash recognizes `echo` as the command and passes `hello` and `world` as its arguments. The alias itself does not need to name a file.

## Problem 2

Running this code in an interactive Bash shell produces a command-not-found error:

```bash
alias zz=zz
zz
```

It does not expand forever. While Bash is expanding an alias, it temporarily prevents that same alias from being expanded recursively. After one replacement, the remaining `zz` is treated as a command name and Bash tries normal command lookup.

With the mutually recursive aliases,

```bash
alias aa=bb
alias bb=aa
aa
```

Bash expands `aa` to `bb`, then `bb` back to `aa`, but it does not expand the original alias again. It finally tries to execute a command named `aa`. Normally that produces `aa: command not found`; if a real command named `aa` exists, that command runs instead. The general rule is that alias replacement is rescanned, but an alias already being expanded cannot recursively expand itself.

## Problem 3

For this invocation,

```bash
./experiment.sh a b c d e
```

the output is:

```text
argument number one is a
argument number two is b
rest of the arguments c d e
all arguments a b c d e
```

When a script starts, its command-line arguments become positional parameters. `$1` is the first argument, `$2` is the second, `${@:3}` expands the positional parameters beginning with the third, and `$@` expands all positional parameters. The double quotes surrounding these expansions prevent ordinary splitting of spaces inside an argument.

## Problem 4

The first line, `#!/bin/bash`, is a **shebang**. When the executable script is invoked directly as `./experiment.sh`, the operating system uses this line to select `/bin/bash` as the interpreter and passes the script to it. To Bash, the line begins with `#` and is a comment. When the script is invoked explicitly with `bash ./experiment.sh`, the `bash` command already selects the interpreter, so the shebang does not make that choice.

## Problem 5

For this invocation,

```bash
bash ./experiment.sh a 'b c' d
```

the output is:

```text
argument number one is a
argument number two is b c
rest of the arguments d
all arguments a b c d
```

Single quotes tell the calling shell to pass `b c` as one argument rather than two tokens, so the script receives three positional parameters: `a`, `b c`, and `d`. Inside the script, the double-quoted `$2` preserves the embedded space. `${@:3}` starts at the third parameter, so it expands only to `d`. The final `echo` prints all three parameters separated by spaces, so its display does not visually preserve the boundary around `b c` even though it was one argument.

## Problem 6

`RUN` and `CMD` apply at different times:

- `RUN` executes while the image is being built and saves the resulting filesystem changes in a new image layer. Installing a package is a typical use.
- `CMD` does not run during the build. It supplies the default command or default arguments when a container is later started from the image. Only the last `CMD` in a Dockerfile takes effect, and a command supplied to `docker run` can override it.

Both instructions support shell and exec forms, but their build-time versus container-start-time roles are the main difference. 

## Problem 7

1. **`apt`** is the system package manager used by Debian and Ubuntu Linux. It installs operating-system-level programs and libraries from configured repositories. In a Dockerfile we run `apt-get update` before installing and remove cached package lists afterward.
2. **`pip`** is Python's package installer. It installs Python packages, usually from the Python Package Index, into the selected Python environment.
3. **`install.packages()`** is an R function that downloads and installs R packages, usually from CRAN, into an R library.

The important distinction is scope: `apt` manages the Linux system, while `pip` and `install.packages()` manage packages for Python and R respectively.

## Problem 8

The `Dockerfile` uses `rocker/rstudio` as its base. It refreshes Ubuntu's package index, installs the manual-page program, and pipes answers from `yes` into the interactive `unminimize` command so the removed documentation is restored during a noninteractive image build. The package-list cache is removed at the end of the same `RUN` instruction.

## Problem 9

The script `compare_man_pages.sh` counts the output lines from `man man`, `man ls`, and `man find`, records each result as `command,count` in a temporary file under `/tmp`, and numerically sorts the second comma-delimited column in descending order. It deletes the temporary file when finished. The precise counts depend on the versions of the manual pages in the image, so the script calculates them rather than hard-coding them.

## Problem 10

This repository contains `README.md` and the `Dockerfile` from Problem 8.
