# Complete Build and Usage Guide

## Overview

This package provides two Apptainer container definitions for portable LaTeX environments:

1. **`texlive.def`** - Alpine-based, lightweight (~1.5-2 GB)
2. **`texlive-full.def`** - Upstream TeXLive, full-featured (~4-5 GB)

Both meet all your requirements:
- ✅ Lightweight base (Alpine Linux)
- ✅ Full TeXLive distribution with common packages
- ✅ User-mode tlmgr (packages install to TEXMFHOME)
- ✅ TEXMFHOME environment variable support
- ✅ Symlink-based command execution

## Quick Start (5 Minutes)

```bash
# 1. Choose and build your container
sudo apptainer build texlive.sif texlive.def

# 2. Run the setup script
chmod +x setup.sh
./setup.sh

# 3. Start using LaTeX
pdflatex document.tex
```

## Prerequisites

### Required Software

- **Apptainer/Singularity** (version 1.0 or later)
  - Install: https://apptainer.org/docs/admin/main/installation.html
  - For Ubuntu/Debian: `sudo apt install apptainer`
  - For Fedora: `sudo dnf install apptainer`

- **Sudo access** (only needed for building)

### System Requirements

| Version | Disk Space | RAM | Build Time |
|---------|-----------|-----|------------|
| Alpine | 3-4 GB free | 2 GB | 10-20 min |
| Upstream | 8-10 GB free | 4 GB | 30-60 min |

## Step-by-Step Build Process

### Option 1: Alpine Version (Recommended for Most Users)

```bash
# Navigate to your working directory
cd ~/latex-containers

# Build the container (requires sudo)
sudo apptainer build texlive.sif texlive.def

# Wait for build to complete...
# You'll see: "INFO:    Build complete: texlive.sif"
```

**Build time:** 10-20 minutes depending on your connection

### Option 2: Upstream Version (For Power Users)

```bash
# Navigate to your working directory
cd ~/latex-containers

# Build the container (requires sudo)
sudo apptainer build texlive.sif texlive-full.def

# Wait for build to complete...
# This takes longer as it downloads full TeXLive
```

**Build time:** 30-60 minutes depending on your connection

### Troubleshooting Build Issues

**Issue:** Build fails with permission error
```bash
# Solution: Ensure you're using sudo
sudo apptainer build texlive.sif texlive.def
```

**Issue:** Out of disk space
```bash
# Check available space
df -h /tmp

# Set custom temp directory with more space
export APPTAINER_TMPDIR=/path/to/larger/tmp
sudo -E apptainer build texlive.sif texlive.def
```

**Issue:** Network timeout during build
```bash
# Increase timeout (in your definition file)
# Add to %post section:
export HTTP_TIMEOUT=3600
```

## Setting Up the Environment

### Automated Setup (Recommended)

The included setup script handles everything:

```bash
# Make script executable
chmod +x setup.sh

# Run setup
./setup.sh

# Follow the prompts to:
# 1. Choose where to create symlinks
# 2. Optionally add to PATH
# 3. Optionally create a test document
```

### Manual Setup

If you prefer manual setup:

```bash
# Create directory for symlinks
mkdir -p ~/bin/latex

# Create symlinks for common commands
cd ~/bin/latex
ln -s /path/to/texlive.sif pdflatex
ln -s /path/to/texlive.sif lualatex
ln -s /path/to/texlive.sif xelatex
ln -s /path/to/texlive.sif bibtex
ln -s /path/to/texlive.sif latexmk
ln -s /path/to/texlive.sif tlmgr
ln -s /path/to/texlive.sif texdoc
ln -s /path/to/texlive.sif kpsewhich

# Add to PATH (add this to ~/.bashrc or ~/.zshrc)
export PATH="$HOME/bin/latex:$PATH"

# Apply changes
source ~/.bashrc
```

## Configuring TEXMFHOME

### Default Configuration

By default, packages are installed to `~/texmf`:

```bash
# Check current TEXMFHOME
./texlive.sif kpsewhich -var-value TEXMFHOME
# Output: /home/username/texmf
```

### Custom Configuration

Set a custom location for user packages:

```bash
# Option 1: Set for current session
export TEXMFHOME=$HOME/.local/share/texmf

# Option 2: Set permanently (add to ~/.bashrc)
echo 'export TEXMFHOME=$HOME/.local/share/texmf' >> ~/.bashrc
source ~/.bashrc

# Option 3: Project-specific
cd my-project
export TEXMFHOME=$(pwd)/texmf

# Verify
./texlive.sif kpsewhich -var-value TEXMFHOME
```

### Multiple TEXMFHOME Directories

For different projects:

```bash
# Create a script: ~/bin/latex-project-a
#!/bin/bash
export TEXMFHOME=$HOME/projects/project-a/texmf
pdflatex "$@"

# Make executable
chmod +x ~/bin/latex-project-a

# Use it
latex-project-a document.tex
```

## Testing Your Installation

### Test 1: Basic Compilation

```bash
# Create a test document
cat > test.tex << 'EOF'
\documentclass{article}
\begin{document}
Hello, LaTeX!
\end{document}
EOF

# Compile
pdflatex test.tex

# Check for output
ls -lh test.pdf
```

### Test 2: User Package Installation

```bash
# Search for a package
tlmgr search algorithm2e

# Install it
tlmgr install algorithm2e

# Verify installation
tlmgr list --only-installed | grep algorithm2e

# Create test document using the package
cat > algorithm-test.tex << 'EOF'
\documentclass{article}
\usepackage{algorithm2e}
\begin{document}
\begin{algorithm}
\KwData{this text}
\KwResult{how to write algorithm}
\end{algorithm}
\end{document}
EOF

# Compile
pdflatex algorithm-test.tex
```

### Test 3: Symlink Functionality

```bash
# Test that symlinks work
which pdflatex
# Should show: /home/username/bin/latex/pdflatex

# Test execution
pdflatex --version
# Should show: pdfTeX version...

# Test tlmgr symlink
tlmgr --version
# Should show: tlmgr version...
```

### Test 4: TEXMFHOME

```bash
# Set custom TEXMFHOME
export TEXMFHOME=$HOME/test-texmf

# Install a package
tlmgr install upquote

# Verify it's in the correct location
ls -la $HOME/test-texmf/

# Should see: tlpkg/ directory and package files
```

## Daily Usage Workflows

### Workflow 1: Simple Document

```bash
# Create document
nano document.tex

# Compile
pdflatex document.tex

# View result
evince document.pdf  # or your PDF viewer
```

### Workflow 2: Document with Bibliography

```bash
# Compile with latexmk (handles everything)
latexmk -pdf document.tex

# Or manually
pdflatex document.tex
bibtex document
pdflatex document.tex
pdflatex document.tex
```

### Workflow 3: Continuous Preview

```bash
# Start continuous compilation
latexmk -pdf -pvc document.tex

# Edit document in another window
# PDF updates automatically on save

# Stop with Ctrl+C
```

### Workflow 4: Installing New Packages

```bash
# Compilation fails with missing package
pdflatex document.tex
# Error: File `tikz-3dplot.sty' not found

# Search and install
tlmgr search tikz-3dplot
tlmgr install tikz-3dplot

# Try compilation again
pdflatex document.tex
# Success!
```

## Advanced Configuration

### Custom Command Wrappers

Create a wrapper script for common options:

```bash
# Create ~/bin/pdflatex-draft
#!/bin/bash
pdflatex -interaction=nonstopmode -draftmode "$@"

chmod +x ~/bin/pdflatex-draft

# Use it
pdflatex-draft document.tex
```

### Integration with Makefile

```makefile
# Makefile for LaTeX project
LATEX = pdflatex
BIBTEX = bibtex
TARGETS = report.pdf presentation.pdf

all: $(TARGETS)

%.pdf: %.tex
	$(LATEX) $<
	$(BIBTEX) $*
	$(LATEX) $<
	$(LATEX) $<

clean:
	rm -f *.aux *.log *.bbl *.blg *.out *.toc

.PHONY: all clean
```

### Integration with Git

```bash
# .gitignore for LaTeX projects
*.aux
*.log
*.bbl
*.blg
*.out
*.toc
*.lot
*.lof
*.fls
*.fdb_latexmk
*.synctex.gz

# Keep package list
!packages.txt

# Keep source files
!*.tex
!*.bib
```

### Shell Functions

Add to `.bashrc`:

```bash
# Quick LaTeX compilation
ltx() {
    pdflatex -interaction=nonstopmode "$1" && \
    evince "${1%.tex}.pdf" &
}

# Install LaTeX package
ltx-install() {
    tlmgr search "$1"
    read -p "Install $1? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        tlmgr install "$1"
    fi
}
```

## Upgrading and Maintenance

### Updating User Packages

```bash
# Check for package updates
tlmgr update --list

# Update all packages
tlmgr update --all

# Update tlmgr itself
tlmgr update --self
```

### Rebuilding the Container

When to rebuild:
- New TeXLive version available
- Need to add system-level tools
- Want to change base configuration

```bash
# Save your TEXMFHOME packages
tlmgr list --only-installed > my-packages.txt

# Rebuild container
sudo apptainer build --force texlive-new.sif texlive.def

# Test new container
./texlive-new.sif pdflatex test.tex

# If successful, replace old container
mv texlive-new.sif texlive.sif

# Reinstall your packages from list
while read pkg; do
    tlmgr install "$pkg" 2>/dev/null
done < my-packages.txt
```

### Cleaning Up

```bash
# Remove LaTeX auxiliary files
latexmk -c

# Remove everything including PDF
latexmk -C

# Clean TEXMFHOME (careful!)
rm -rf $TEXMFHOME/*
```

## Multi-User Setup

### Shared Installation

```bash
# Build container in shared location (as admin)
sudo apptainer build /opt/texlive/texlive.sif texlive.def

# Users create their own symlinks
ln -s /opt/texlive/texlive.sif ~/bin/pdflatex
ln -s /opt/texlive/texlive.sif ~/bin/tlmgr

# Each user has their own TEXMFHOME
export TEXMFHOME=$HOME/texmf
```

### System-Wide Setup

```bash
# Install in system location
sudo mkdir -p /usr/local/texlive
sudo apptainer build /usr/local/texlive/texlive.sif texlive.def

# Create wrapper scripts in /usr/local/bin
sudo cat > /usr/local/bin/pdflatex << 'EOF'
#!/bin/bash
exec /usr/local/texlive/texlive.sif pdflatex "$@"
EOF

sudo chmod +x /usr/local/bin/pdflatex

# Repeat for other commands
```

## Troubleshooting Common Issues

### Issue: Container won't execute

```bash
# Check file permissions
ls -l texlive.sif

# Should be executable
chmod +x texlive.sif
```

### Issue: Command not found after creating symlinks

```bash
# Verify symlink
ls -l ~/bin/pdflatex

# Check PATH
echo $PATH

# Add to PATH if missing
export PATH="$HOME/bin:$PATH"

# Make permanent
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
```

### Issue: Package won't install via tlmgr

```bash
# For Alpine version: tlmgr might be limited
# Workaround: Manual installation

# Download package from CTAN
wget https://mirrors.ctan.org/install/macros/latex/contrib/package.tds.zip

# Extract to TEXMFHOME
mkdir -p $TEXMFHOME
cd $TEXMFHOME
unzip /path/to/package.tds.zip

# Update filename database
mktexlsr $TEXMFHOME
```

### Issue: Compilation fails with mysterious errors

```bash
# Clear auxiliary files
rm *.aux *.log *.out

# Try again
pdflatex document.tex

# If still failing, try with more verbose output
pdflatex -interaction=errorstopmode document.tex
```

### Issue: TEXMFHOME packages not found

```bash
# Verify TEXMFHOME is set
echo $TEXMFHOME

# Check package is actually there
ls -la $TEXMFHOME/tex/latex/

# Update filename database
mktexlsr $TEXMFHOME

# Verify LaTeX can find it
kpsewhich package.sty
```

## Best Practices

1. **Use version control** for your LaTeX documents
2. **Keep a package list** (`tlmgr list --only-installed > packages.txt`)
3. **Use latexmk** instead of running pdflatex multiple times
4. **Set TEXMFHOME** in your shell profile for consistency
5. **Test on simple documents** before complex ones
6. **Back up your TEXMFHOME** periodically
7. **Document your package dependencies** in your project README
8. **Use continuous preview mode** (`latexmk -pdf -pvc`) while writing

## Next Steps

1. **Read the Quick Reference** (`QUICK_REFERENCE.md`) for command cheat sheet
2. **Check Version Comparison** (`VERSION_COMPARISON.md`) if you're unsure which version to use
3. **Read the README** (`README.md`) for detailed features and workflows
4. **Start writing!** Create your first document and experiment

## Getting Help

- **Apptainer issues**: https://apptainer.org/docs/
- **LaTeX questions**: https://tex.stackexchange.com/
- **TeXLive documentation**: `texdoc <package-name>`
- **Package documentation**: https://ctan.org/

## Summary

You now have a complete, portable LaTeX environment that:
- ✅ Works anywhere Apptainer is installed
- ✅ Allows package installation without root
- ✅ Supports custom package locations
- ✅ Works seamlessly via symlinks
- ✅ Requires no system-wide LaTeX installation

Enjoy your hassle-free LaTeX experience!
