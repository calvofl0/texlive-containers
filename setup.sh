#!/bin/bash

# Setup script for the LaTeX Apptainer container
# This script creates convenient symlinks and optionally adds them to PATH

set -e

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}LaTeX Apptainer Container Setup${NC}"
echo "=================================="
echo

# Find the SIF file
SIF_FILE=""
if [ -f "texlive.sif" ]; then
    SIF_FILE="$(pwd)/texlive.sif"
elif [ -f "../texlive.sif" ]; then
    SIF_FILE="$(cd .. && pwd)/texlive.sif"
else
    echo -e "${RED}Error: texlive.sif not found in current or parent directory${NC}"
    echo "Please run this script from the directory containing texlive.sif"
    exit 1
fi

echo -e "Found SIF file: ${GREEN}$SIF_FILE${NC}"
echo

# Ask where to create symlinks
echo "Where would you like to create the LaTeX command symlinks?"
echo "1) ~/bin/latex (recommended - separate directory)"
echo "2) ~/bin (common for user binaries)"
echo "3) Current directory"
echo "4) Custom location"
read -p "Choose [1-4]: " choice

case $choice in
    1)
        LINK_DIR="$HOME/bin/latex"
        ;;
    2)
        LINK_DIR="$HOME/bin"
        ;;
    3)
        LINK_DIR="$(pwd)"
        ;;
    4)
        read -p "Enter custom directory path: " LINK_DIR
        LINK_DIR="${LINK_DIR/#\~/$HOME}"  # Expand ~
        ;;
    *)
        echo -e "${RED}Invalid choice${NC}"
        exit 1
        ;;
esac

# Create directory if it doesn't exist
if [ ! -d "$LINK_DIR" ]; then
    echo -e "${YELLOW}Creating directory: $LINK_DIR${NC}"
    mkdir -p "$LINK_DIR"
fi

echo -e "Creating symlinks in: ${GREEN}$LINK_DIR${NC}"
echo

# List of commands to create symlinks for
COMMANDS=(
    "pdflatex"
    "latex"
    "lualatex"
    "xelatex"
    "bibtex"
    "biber"
    "makeindex"
    "pdfcrop"
    "latexmk"
    "texdoc"
    "kpsewhich"
    "tlmgr"
)

# Create symlinks
echo "Creating symlinks..."
for cmd in "${COMMANDS[@]}"; do
    link_path="$LINK_DIR/$cmd"
    if [ -L "$link_path" ]; then
        echo -e "  ${YELLOW}⚠${NC}  $cmd (already exists, skipping)"
    else
        ln -s "$SIF_FILE" "$link_path"
        echo -e "  ${GREEN}✓${NC}  $cmd"
    fi
done

echo
echo -e "${GREEN}Symlinks created successfully!${NC}"
echo

# Check if directory is in PATH
if [[ ":$PATH:" != *":$LINK_DIR:"* ]]; then
    echo -e "${YELLOW}Note: $LINK_DIR is not in your PATH${NC}"
    echo
    echo "To use the commands directly (without ./), add this directory to your PATH:"
    echo
    
    # Detect shell
    if [ -n "$BASH_VERSION" ]; then
        SHELL_RC="$HOME/.bashrc"
    elif [ -n "$ZSH_VERSION" ]; then
        SHELL_RC="$HOME/.zshrc"
    else
        SHELL_RC="$HOME/.profile"
    fi
    
    echo -e "Add this line to ${GREEN}$SHELL_RC${NC}:"
    echo
    echo "    export PATH=\"$LINK_DIR:\$PATH\""
    echo
    read -p "Would you like me to add it automatically? [y/N]: " add_path
    
    if [[ "$add_path" =~ ^[Yy]$ ]]; then
        echo >> "$SHELL_RC"
        echo "# LaTeX Apptainer container" >> "$SHELL_RC"
        echo "export PATH=\"$LINK_DIR:\$PATH\"" >> "$SHELL_RC"
        echo -e "${GREEN}Added to $SHELL_RC${NC}"
        echo "Run 'source $SHELL_RC' or start a new terminal to apply changes"
    fi
else
    echo -e "${GREEN}✓ $LINK_DIR is already in your PATH${NC}"
fi

echo
echo "Setup complete! You can now use LaTeX commands:"
echo
echo "Examples:"
if [[ ":$PATH:" == *":$LINK_DIR:"* ]] || [ "$choice" -eq 3 ]; then
    echo "  pdflatex document.tex"
    echo "  tlmgr search tikz"
    echo "  tlmgr install algorithm2e"
    echo "  texdoc beamer"
else
    echo "  $LINK_DIR/pdflatex document.tex"
    echo "  $LINK_DIR/tlmgr search tikz"
    echo "  $LINK_DIR/tlmgr install algorithm2e"
    echo "  $LINK_DIR/texdoc beamer"
    echo
    echo "Or after adding to PATH:"
    echo "  pdflatex document.tex"
    echo "  tlmgr install algorithm2e"
fi

echo
echo "Optional: Set TEXMFHOME to customize package installation location:"
echo "  export TEXMFHOME=\$HOME/.local/share/texmf"
echo

# Offer to create a test document
echo
read -p "Would you like to create a test LaTeX document? [y/N]: " create_test

if [[ "$create_test" =~ ^[Yy]$ ]]; then
    TEST_DIR="$HOME/latex-test"
    mkdir -p "$TEST_DIR"
    
    cat > "$TEST_DIR/test.tex" << 'EOF'
\documentclass{article}
\usepackage[utf8]{inputenc}
\usepackage{amsmath}
\usepackage{graphicx}

\title{LaTeX Apptainer Test Document}
\author{Your Name}
\date{\today}

\begin{document}

\maketitle

\section{Introduction}
This is a test document to verify that your LaTeX Apptainer container is working correctly.

\section{Mathematical Equations}
Here's an inline equation: $E = mc^2$

And a display equation:
\[
\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}
\]

\section{Lists}
\begin{itemize}
    \item First item
    \item Second item
    \item Third item
\end{itemize}

\section{Conclusion}
If this document compiles successfully, your LaTeX environment is ready to use!

\end{document}
EOF

    echo -e "${GREEN}Test document created: $TEST_DIR/test.tex${NC}"
    echo
    echo "To compile it:"
    if [[ ":$PATH:" == *":$LINK_DIR:"* ]]; then
        echo "  cd $TEST_DIR"
        echo "  pdflatex test.tex"
    else
        echo "  cd $TEST_DIR"
        echo "  $LINK_DIR/pdflatex test.tex"
    fi
fi

echo
echo -e "${GREEN}Setup complete! Happy LaTeXing!${NC}"
