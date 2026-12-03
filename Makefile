# Builds every diagram / document from its TikZ source (*.tex) next to it.
# The pre-TikZ originals are kept as *_orig.png / *_orig.pdf for comparison.
#
#   make            build everything
#   make <target>   build one file, e.g. make 03-c4-model/c4-l1-system.drawio.png
#   make clean      remove LaTeX intermediates (build/)
#   make distclean  also remove the generated PNG/PDF files
#
# Needs pdflatex (TeX Live with TikZ + standalone) and pdftoppm (poppler-utils).

LATEX      ?= pdflatex
LATEXFLAGS ?= -interaction=nonstopmode -halt-on-error
PDFTOPPM   ?= pdftoppm
BUILD      := build

C4 := 03-c4-model

# PNG resolution: drawing units are points, so 72 dpi = scale 1 of the
# original export, 144 dpi = scale 2, ...
DPI ?= 144

PNGS_1X := $(C4)/c4-l1-system.drawio.png \
           $(C4)/c4-l2-container.drawio.png \
           $(C4)/c4-l3-api-application.drawio.png
PNGS_2X := $(C4)/C4-l3-UI.drawio.png \
           $(C4)/c4-l3-background-worker.drawio.png \
           $(C4)/c4-deployment-dev.drawio.png \
           $(C4)/c4-deployment-production.drawio.png \
           $(C4)/dynamic-diagram/study-room-gym-booking-dynamic-diagram.drawio.png
PNGS_OTHER := $(C4)/dynamic-diagram/student-registration-dynamic-diagram.png

PNGS := $(PNGS_1X) $(PNGS_2X) $(PNGS_OTHER)
PDFS := 02-decomposition/architecture-decomposition.pdf

$(PNGS_1X): DPI = 72
$(PNGS_OTHER): DPI = 162

.PHONY: all clean distclean
all: $(PNGS) $(PDFS)

# Run pdflatex into build/<dir>/; print the log only when it fails.
define compile
	@mkdir -p $(BUILD)/$(dir $<)
	@echo "  LATEX  $<"
	@$(LATEX) $(LATEXFLAGS) -output-directory=$(BUILD)/$(dir $<) $< >/dev/null \
	  || { grep -A5 '^!' $(BUILD)/$*.log; exit 1; }
endef

%.png: %.tex
	$(compile)
	@echo "  PNG    $@ ($(DPI) dpi)"
	@$(PDFTOPPM) -r $(DPI) -png -singlefile $(BUILD)/$*.pdf $*

%.pdf: %.tex
	$(compile)
	@cp $(BUILD)/$*.pdf $@

clean:
	rm -rf $(BUILD)

distclean: clean
	rm -f $(PNGS) $(PDFS)
