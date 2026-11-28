FROM rocker/verse:latest

USER root

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       make pandoc libuv1-dev texlive-xetex texlive-latex-extra \
       texlive-fonts-recommended lmodern \
    && rm -rf /var/lib/apt/lists/*

RUN Rscript --vanilla -e "packages <- c('readxl', 'ggplot2', 'uwot', 'rmarkdown', 'knitr'); \
    install.packages(packages, repos = 'https://cloud.r-project.org'); \
    stopifnot(all(vapply(packages, requireNamespace, logical(1), quietly = TRUE))); \
    stopifnot(rmarkdown::pandoc_available(), all(nzchar(Sys.which(c('make', 'xelatex'))))); \
    stopifnot(all(c('seed', 'n_threads', 'n_sgd_threads', 'fast_sgd') %in% names(formals(uwot::umap))))"

WORKDIR /home/rstudio/work

RUN chmod 755 /home/rstudio
