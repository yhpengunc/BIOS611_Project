RSCRIPT ?= Rscript

.PHONY: all descriptive body-fat-pca body-fat-umap body-fat-logistic metabolic-descriptive metabolic-pca metabolic-umap metabolic-logistic report html pdf clean
all: report

descriptive: derived_data/body_fat_summary.csv figures/01_body_fat_distributions.png metabolic-descriptive

body-fat-pca: derived_data/body_fat_pca.rds figures/02_pca_scree.png

body-fat-umap: derived_data/body_fat_umap.rds figures/03_body_fat_umap.png

body-fat-logistic: derived_data/body_fat_logistic.rds figures/04_body_fat_logistic_roc.png

metabolic-descriptive: derived_data/metabolic_summary.csv derived_data/metabolic_correlations.csv figures/05_metabolic_distributions.png

metabolic-pca: derived_data/metabolic_pca.rds figures/06_metabolic_pca_scree.png

metabolic-umap: derived_data/metabolic_umap.rds figures/07_metabolic_umap.png

metabolic-logistic: derived_data/metabolic_logistic.rds figures/08_metabolic_logistic_roc.png

report: report.html report.pdf

html: report.html

pdf: report.pdf

derived_data/body_fat_summary.csv: scripts/body_fat_summary.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/body_fat_summary.R

figures/01_body_fat_distributions.png: scripts/figure1_body_fat.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/figure1_body_fat.R

derived_data/body_fat_pca.rds: scripts/body_fat_pca.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/body_fat_pca.R

figures/02_pca_scree.png: scripts/figure2_pca_scree.R derived_data/body_fat_pca.rds
	$(RSCRIPT) --vanilla scripts/figure2_pca_scree.R

derived_data/body_fat_umap.rds: scripts/body_fat_umap.R derived_data/body_fat_pca.rds
	$(RSCRIPT) --vanilla scripts/body_fat_umap.R

figures/03_body_fat_umap.png: scripts/figure3_body_fat_umap.R derived_data/body_fat_umap.rds
	$(RSCRIPT) --vanilla scripts/figure3_body_fat_umap.R

derived_data/body_fat_logistic.rds: scripts/body_fat_logistic.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/body_fat_logistic.R

figures/04_body_fat_logistic_roc.png: scripts/figure4_logistic_roc.R derived_data/body_fat_logistic.rds
	$(RSCRIPT) --vanilla scripts/figure4_logistic_roc.R

derived_data/metabolic_summary.csv: scripts/metabolic_summary.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/metabolic_summary.R

derived_data/metabolic_correlations.csv: scripts/metabolic_correlations.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/metabolic_correlations.R

figures/05_metabolic_distributions.png: scripts/figure5_metabolic.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/figure5_metabolic.R

derived_data/metabolic_pca.rds: scripts/metabolic_pca.R source_data/gallstone.xlsx
	$(RSCRIPT) --vanilla scripts/metabolic_pca.R

figures/06_metabolic_pca_scree.png: scripts/figure6_metabolic_scree.R derived_data/metabolic_pca.rds
	$(RSCRIPT) --vanilla scripts/figure6_metabolic_scree.R

derived_data/metabolic_umap.rds: scripts/metabolic_umap.R derived_data/metabolic_pca.rds
	$(RSCRIPT) --vanilla scripts/metabolic_umap.R

figures/07_metabolic_umap.png: scripts/figure7_metabolic_umap.R derived_data/metabolic_umap.rds
	$(RSCRIPT) --vanilla scripts/figure7_metabolic_umap.R

derived_data/metabolic_logistic.rds: scripts/metabolic_logistic.R source_data/gallstone.xlsx derived_data/body_fat_logistic.rds
	$(RSCRIPT) --vanilla scripts/metabolic_logistic.R

figures/08_metabolic_logistic_roc.png: scripts/figure8_metabolic_roc.R derived_data/metabolic_logistic.rds
	$(RSCRIPT) --vanilla scripts/figure8_metabolic_roc.R

report.html report.pdf: report.Rmd \
             derived_data/body_fat_summary.csv figures/01_body_fat_distributions.png \
             derived_data/body_fat_pca.rds figures/02_pca_scree.png \
             derived_data/body_fat_umap.rds figures/03_body_fat_umap.png \
             derived_data/body_fat_logistic.rds figures/04_body_fat_logistic_roc.png \
             derived_data/metabolic_summary.csv derived_data/metabolic_correlations.csv \
             figures/05_metabolic_distributions.png \
             derived_data/metabolic_pca.rds figures/06_metabolic_pca_scree.png \
             derived_data/metabolic_umap.rds figures/07_metabolic_umap.png \
             derived_data/metabolic_logistic.rds figures/08_metabolic_logistic_roc.png

report.html:
	$(RSCRIPT) --vanilla -e "rmarkdown::render('report.Rmd', output_format = 'html_document', output_file = 'report.html', clean = TRUE)"

report.pdf:
	$(RSCRIPT) --vanilla -e "rmarkdown::render('report.Rmd', output_format = 'pdf_document', output_file = 'report.pdf', clean = TRUE)"

clean:
	rm -f derived_data/body_fat_summary.csv figures/01_body_fat_distributions.png report.html report.pdf
	rm -f derived_data/body_fat_pca.rds figures/02_pca_scree.png
	rm -f derived_data/body_fat_umap.rds figures/03_body_fat_umap.png
	rm -f derived_data/body_fat_logistic.rds figures/04_body_fat_logistic_roc.png
	rm -f derived_data/metabolic_summary.csv derived_data/metabolic_correlations.csv figures/05_metabolic_distributions.png
	rm -f derived_data/metabolic_pca.rds figures/06_metabolic_pca_scree.png
	rm -f derived_data/metabolic_umap.rds figures/07_metabolic_umap.png
	rm -f derived_data/metabolic_logistic.rds figures/08_metabolic_logistic_roc.png
