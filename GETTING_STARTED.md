# Getting Started in 5 Minutes

## What You Get

Two complete, portable LaTeX environments in single-file containers:
- **texlive.def** - Lightweight Alpine version (~2 GB)
- **texlive-full.def** - Full-featured upstream version (~5 GB)

## Installation

### 1. Build the Container (Choose One)

**Option A: Lightweight (Recommended for most users)**
```bash
sudo apptainer build texlive.sif texlive.def
```

**Option B: Full-featured (For power users)**
```bash
sudo apptainer build texlive.sif texlive-full.def
```

*Build time: 10-60 minutes depending on version and connection*

### 2. Set Up Symlinks

**Automated:**
```bash
./setup.sh
```

**Manual:**
```bash
mkdir -p ~/bin
cd ~/bin
ln -s /path/to/texlive.sif pdflatex
ln -s /path/to/texlive.sif tlmgr
ln -s /path/to/texlive.sif latexmk
export PATH="$HOME/bin:$PATH"
```

### 3. Start Using LaTeX

```bash
# Create a document
cat > hello.tex << 'EOF'
\documentclass{article}
\begin{document}
Hello, LaTeX!
\end{document}
EOF

# Compile it
pdflatex hello.tex

# View the PDF
evince hello.pdf
```

## Common Commands

```bash
# Compile document
pdflatex document.tex

# Compile with automatic reruns (recommended)
latexmk -pdf document.tex

# Continuous preview (recompiles on save)
latexmk -pdf -pvc document.tex

# Search for packages
tlmgr search tikz

# Install packages
tlmgr install algorithm2e

# View package documentation
texdoc beamer
```

## Installing Additional Packages

```bash
# Packages install to ~/texmf by default
tlmgr install package-name

# Or set a custom location
export TEXMFHOME=$HOME/.local/share/texmf
tlmgr install package-name
```

## Key Features

✅ **No system installation needed** - Everything in one file  
✅ **User-mode package management** - Install packages without sudo  
✅ **Portable** - Copy the .sif file anywhere  
✅ **Flexible** - Custom package locations via TEXMFHOME  
✅ **Symlink magic** - Commands work naturally  

## File Organization

```
~/
├── texlive.sif              # The container
├── bin/                     # Your symlinks
│   ├── pdflatex -> texlive.sif
│   ├── tlmgr -> texlive.sif
│   └── latexmk -> texlive.sif
├── texmf/                   # User packages (default)
│   ├── tex/
│   └── tlpkg/
└── documents/               # Your LaTeX projects
    ├── paper/
    │   ├── main.tex
    │   └── references.bib
    └── presentation/
        └── slides.tex
```

## Quick Troubleshooting

**Missing package error?**
```bash
tlmgr install missing-package-name
```

**Symlinks not working?**
```bash
export PATH="$HOME/bin:$PATH"
# Add to ~/.bashrc to make permanent
```

**Need more help?**
- See `BUILD_GUIDE.md` for detailed instructions
- See `QUICK_REFERENCE.md` for command reference
- See `VERSION_COMPARISON.md` to choose between versions

## Example Workflow

```bash
# 1. Create a new project
mkdir my-paper && cd my-paper

# 2. Write your document
nano paper.tex

# 3. Compile
latexmk -pdf paper.tex

# 4. Need a package?
tlmgr install tikz-3dplot

# 5. Compile again
latexmk -pdf paper.tex

# 6. Done!
evince paper.pdf
```

## That's It!

You now have a complete LaTeX environment. Start writing!

For detailed documentation, see:
- `README.md` - Complete feature documentation
- `BUILD_GUIDE.md` - Step-by-step setup
- `QUICK_REFERENCE.md` - Command cheat sheet
- `VERSION_COMPARISON.md` - Choosing the right version
