# Gallstone Disease: Body Fat and Metabolic Profiles

Yihao Peng

This project examines associations of body fat and blood glucose and lipid
measurements with gallstone status in 319 participants from the
[UCI Gallstone dataset](https://archive.ics.uci.edu/dataset/1150/gallstone-1).

Read the [PDF report](report.pdf), or download the [HTML report](report.html)
and open it locally. Both reports can be rebuilt using the instructions below.

## Reproduce the project

Install and start [Docker](https://docs.docker.com/get-started/get-docker/),
then clone or download this repository. Run the commands below in a Bash
terminal (macOS, Linux, or Windows WSL). The initial image build requires an
internet connection.

The Dockerfile builds the environment from the public `rocker/verse:latest`
image and installs the project's R packages, Make, Pandoc, and PDF tools.
Docker downloads the base image when needed. No preinstalled course or
project image, host R installation, or host LaTeX installation is required.

### Start RStudio

From the repository root, run:

```bash
bash start.sh
```

This builds `bios611-final-project`, mounts the repository at
`/home/rstudio/work`, and starts RStudio. Open
[http://localhost:8787](http://localhost:8787) in a browser. Log in with
username `rstudio` and the randomly generated password printed in the
startup terminal. For rootless Docker, follow the login username shown in
the startup log. Keep that terminal running while using RStudio.

In the RStudio **Terminal** tab, run:

```bash
cd /home/rstudio/work
make
```

The Makefile creates nine intermediate analysis files in `derived_data/`,
eight plots in `figures/`, and both `report.html` and `report.pdf`. The
mounted directory saves all outputs back to the local repository. Files
that are already up to date are reused.

For a complete rebuild, run in the same terminal:

```bash
make clean
make
```

The clean target preserves the source workbook, analysis scripts, and Rmd.

### Build without opening RStudio

From the repository root on the host, run:

```bash
docker build -t bios611-final-project .
docker run --rm --user "$(id -u):$(id -g)" \
  -v "$PWD:/home/rstudio/work" \
  bios611-final-project make
```

This uses the same environment and Makefile. The explicit `make` command
runs the report build instead of starting RStudio.
For rootless Docker, omit `--user "$(id -u):$(id -g)"` from this command.

## Individual targets

In the container's project directory, build individual outputs with:

```bash
make pdf
make body-fat-pca
make metabolic-logistic
```

Other targets include `html`, `descriptive`, `body-fat-umap`,
`body-fat-logistic`, `metabolic-descriptive`, `metabolic-pca`, and
`metabolic-umap`.

## Project files

- `source_data/gallstone.xlsx`: the original downloaded workbook.
- `scripts/`: analysis and plotting scripts.
- `report.Rmd`: report text, tables, figures, and HTML/PDF formatting.
- `report.pdf` and `report.html`: rendered final reports for reading.
- `Makefile`: dependencies and commands for intermediate files and reports.
- `Dockerfile`: the R, R package, Make, Pandoc, and XeLaTeX environment.
- `start.sh`: builds the image and starts RStudio with the project mounted.
- `.dockerignore`: excludes generated outputs and unrelated files from the
  image build context.

The Dockerfile prepares the environment. The Makefile runs the analysis
and renders the reports. Project data and code are supplied through the
directory mount. The direct R dependencies are `readxl`, `ggplot2`, `uwot`,
`rmarkdown`, and `knitr`.

## Validation

The image was built from the public `rocker/verse` base. RStudio startup and
its login page were checked, and `make` completed as the mapped RStudio
user. The command-line workflow was also tested with networking disabled
and a user ID different from the image's original RStudio user ID.

Both workflows used source-only project copies in paths containing spaces.
Each generated all nine intermediate files, eight figures, the HTML report,
and the 12-page PDF, with output files owned by the host user. A second
RStudio `make` run correctly reported that no work was needed. Summaries,
correlations, PCA variance, and logistic regression results matched the
existing analysis.

The tested environment uses R 4.6.2, readxl 1.6.0, ggplot2 4.0.4,
uwot 0.2.5, rmarkdown 2.32, knitr 1.52, and Pandoc 3.14.
