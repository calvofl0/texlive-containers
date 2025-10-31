# LaTeX Apptainer Quick Reference

## Building the Container

### Option 1: Alpine-based (Lighter, ~1.5-2 GB)
```bash
sudo apptainer build texlive.sif texlive.def
```

### Option 2: Upstream TeXLive (Full features, ~4-5 GB)
```bash
sudo apptainer build texlive.sif texlive-full.def
```

## Initial Setup

```bash
# Run setup script to create symlinks
./setup.sh

# Or manually create symlinks
ln -s /path/to/texlive.sif ~/bin/pdflatex
ln -s /path/to/texlive.sif ~/bin/tlmgr
# ... etc

# Add to PATH (add to ~/.bashrc or ~/.zshrc)
export PATH="$HOME/bin:$PATH"
```

## Common Commands

### Compiling Documents

```bash
# Basic compilation
pdflatex document.tex

# With latexmk (handles multiple runs automatically)
latexmk -pdf document.tex

# Continuous preview mode
latexmk -pdf -pvc document.tex

# Clean auxiliary files
latexmk -c

# Clean everything including PDF
latexmk -C
```

### Different LaTeX Engines

```bash
pdflatex document.tex    # Standard, produces PDF directly
latex document.tex       # Produces DVI (then use dvipdf)
lualatex document.tex    # LuaTeX engine (better Unicode, scripting)
xelatex document.tex     # XeTeX engine (best for fonts, Unicode)
```

### Bibliography

```bash
# Using BibTeX
pdflatex document.tex
bibtex document
pdflatex document.tex
pdflatex document.tex

# Using Biber (for biblatex)
pdflatex document.tex
biber document
pdflatex document.tex
pdflatex document.tex

# Or just use latexmk
latexmk -pdf document.tex
```

## Package Management

### Searching for Packages

```bash
# Search by name
tlmgr search tikz

# Search in package descriptions
tlmgr search --global /algorithm/

# List all available packages (warning: long list!)
tlmgr search --global '*'
```

### Installing Packages

```bash
# Install a single package
tlmgr install algorithm2e

# Install multiple packages
tlmgr install tikz-3dplot pgfplots

# Install all packages matching a pattern
tlmgr install '*algorithm*'
```

### Managing Installed Packages

```bash
# List installed packages
tlmgr list --only-installed

# Check for updates
tlmgr update --list

# Update all packages
tlmgr update --all

# Update tlmgr itself
tlmgr update --self

# Remove a package
tlmgr remove package-name
```

### Custom Package Location

```bash
# Set custom location
export TEXMFHOME=$HOME/.local/share/texmf

# Install packages
tlmgr install package-name

# Make sure it's in your shell profile
echo 'export TEXMFHOME=$HOME/.local/share/texmf' >> ~/.bashrc
```

## Finding Information

### Package Documentation

```bash
# View package documentation
texdoc tikz
texdoc beamer
texdoc amsmath

# Search documentation
texdoc -s graph
```

### Finding Files

```bash
# Find where a package is installed
kpsewhich article.cls
kpsewhich tikz.sty

# Show TEXMFHOME location
kpsewhich -var-value TEXMFHOME

# Show all search paths
kpsewhich --show-path=tex
```

## Troubleshooting

### Missing Package

**Error:** `! LaTeX Error: File 'package.sty' not found.`

```bash
# Find and install the package
tlmgr search package.sty
tlmgr install package-name
```

### Font Issues

```bash
# Update font cache
fc-cache -fv

# List available fonts
fc-list
```

### Compilation Hangs

```bash
# Try with non-stop mode
pdflatex -interaction=nonstopmode document.tex

# Or batchmode (no output)
pdflatex -interaction=batchmode document.tex
```

### Clear LaTeX Cache

```bash
# Remove auxiliary files
rm *.aux *.log *.out *.toc *.lof *.lot

# Or use latexmk
latexmk -c
```

### Package Database Issues

```bash
# Rebuild filename database
mktexlsr

# Or with tlmgr
tlmgr generate updmap
```

## Document Templates

### Basic Article

```latex
\documentclass{article}
\usepackage[utf8]{inputenc}
\usepackage{amsmath}

\title{My Document}
\author{Your Name}
\date{\today}

\begin{document}
\maketitle

\section{Introduction}
Your content here.

\end{document}
```

### Beamer Presentation

```latex
\documentclass{beamer}
\usetheme{Madrid}

\title{My Presentation}
\author{Your Name}
\date{\today}

\begin{document}

\frame{\titlepage}

\begin{frame}{First Slide}
Content here.
\end{frame}

\end{document}
```

### With Bibliography

```latex
\documentclass{article}
\usepackage[utf8]{inputenc}

\title{My Paper}
\author{Your Name}

\begin{document}
\maketitle

\section{Introduction}
Citation example \cite{key}.

\bibliographystyle{plain}
\bibliography{references}

\end{document}
```

## Makefile Example

```makefile
# Makefile for LaTeX documents
LATEX = pdflatex
BIBTEX = bibtex
TARGET = document

all: $(TARGET).pdf

$(TARGET).pdf: $(TARGET).tex references.bib
	$(LATEX) $(TARGET)
	$(BIBTEX) $(TARGET)
	$(LATEX) $(TARGET)
	$(LATEX) $(TARGET)

clean:
	rm -f *.aux *.log *.bbl *.blg *.out *.toc *.lof *.lot

distclean: clean
	rm -f $(TARGET).pdf

.PHONY: all clean distclean
```

## Best Practices

### 1. Use Version Control
```bash
git init
git add document.tex references.bib
git commit -m "Initial commit"
```

### 2. Use latexmk
Instead of running pdflatex multiple times, use:
```bash
latexmk -pdf document.tex
```

### 3. Keep a Package List
```bash
# Save your installed packages
tlmgr list --only-installed > my-packages.txt

# Later, reinstall from list
while read pkg; do tlmgr install $pkg; done < my-packages.txt
```

### 4. Use Continuous Preview
```bash
# Automatically recompile on changes
latexmk -pdf -pvc document.tex
```

### 5. Organize Large Projects
```
project/
├── main.tex
├── chapters/
│   ├── chapter1.tex
│   ├── chapter2.tex
├── figures/
│   ├── fig1.pdf
├── references.bib
└── Makefile
```

## Environment Variables Reference

```bash
# Package installation directory
export TEXMFHOME=$HOME/texmf

# Additional input directories
export TEXINPUTS=.:./includes//:

# Additional bibliography directories
export BIBINPUTS=.:./bibs//:

# Output directory
export TEXMF_OUTPUT_DIRECTORY=./build
```

## Performance Tips

### Speed Up Compilation

```bash
# Use draft mode (no images)
pdflatex -draftmode document.tex

# Use a faster engine for final output
lualatex document.tex  # Often faster than pdflatex

# Pre-generate format files
fmtutil --all
```

### Reduce PDF Size

```bash
# Use ghostscript to compress
gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 -dPDFSETTINGS=/ebook \
   -dNOPAUSE -dQUIET -dBATCH -sOutputFile=output.pdf input.pdf
```

## Getting Help

```bash
# LaTeX command help
pdflatex --help

# Package documentation
texdoc <package-name>

# tlmgr help
tlmgr --help
tlmgr <command> --help

# Interactive shell
apptainer shell texlive.sif
```

## Useful Packages to Know

| Package | Purpose |
|---------|---------|
| amsmath | Advanced math typesetting |
| graphicx | Include images |
| hyperref | Hyperlinks and PDF metadata |
| geometry | Page layout |
| listings | Source code formatting |
| tikz | Creating graphics |
| biblatex | Modern bibliography |
| beamer | Presentations |
| algorithm2e | Algorithm pseudocode |
| booktabs | Professional tables |

## Resources

- **CTAN**: https://ctan.org (package repository)
- **TeXLive**: https://tug.org/texlive/
- **LaTeX Project**: https://www.latex-project.org/
- **Stack Exchange**: https://tex.stackexchange.com/
- **Overleaf Docs**: https://www.overleaf.com/learn
