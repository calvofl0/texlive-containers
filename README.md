# Portable LaTeX Apptainer Container

A lightweight, portable LaTeX environment using Apptainer (formerly Singularity) that allows users to compile LaTeX documents and install packages without root access or rebuilding the container.

## Features

- ✅ **Lightweight**: Based on Alpine Linux (~1-2 GB final size)
- ✅ **Complete LaTeX distribution**: Full TeXLive installation with most common packages
- ✅ **User-mode package management**: Install additional packages without root via `tlmgr`
- ✅ **Symlink magic**: Create symlinks with LaTeX command names for seamless usage
- ✅ **Flexible package storage**: Use `TEXMFHOME` to control where user packages are installed
- ✅ **Portable**: Single SIF file that works anywhere Apptainer is installed

## Building the Container

### Prerequisites
- Apptainer/Singularity installed (version 1.0+)
- Sudo access (only for building)

### Build Command

```bash
sudo apptainer build texlive.sif texlive.def
```

This will take several minutes as it downloads and installs TeXLive.

## Usage

### Method 1: Direct Execution

```bash
# Compile a document
./texlive.sif pdflatex document.tex

# Install a package
./texlive.sif tlmgr install tikz-3dplot

# Search for packages
./texlive.sif tlmgr search geometry

# View package documentation
./texlive.sif texdoc tikz
```

### Method 2: Symbolic Links (Recommended)

Create symlinks for the commands you use frequently:

```bash
ln -s texlive.sif pdflatex
ln -s texlive.sif lualatex
ln -s texlive.sif xelatex
ln -s texlive.sif bibtex
ln -s texlive.sif latexmk
ln -s texlive.sif tlmgr
ln -s texlive.sif texdoc
```

Then use them as if LaTeX were natively installed:

```bash
./pdflatex document.tex
./latexmk -pdf document.tex
./tlmgr install <package-name>
```

### Method 3: Add to PATH

For even more convenience, add the symlinks directory to your PATH:

```bash
# Create a bin directory for your LaTeX commands
mkdir -p ~/bin/latex
cd ~/bin/latex

# Create symlinks
ln -s /path/to/texlive.sif pdflatex
ln -s /path/to/texlive.sif lualatex
ln -s /path/to/texlive.sif bibtex
ln -s /path/to/texlive.sif tlmgr
ln -s /path/to/texlive.sif latexmk

# Add to PATH in your .bashrc or .zshrc
echo 'export PATH="$HOME/bin/latex:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Now use LaTeX commands directly
pdflatex document.tex
```

## User-Mode Package Management

One of the key features is the ability to install LaTeX packages without root access:

### Default Location

By default, packages are installed to `~/texmf`:

```bash
./tlmgr install algorithm2e
./tlmgr install tikz-3dplot
./tlmgr list --only-installed
```

### Custom Location

Set `TEXMFHOME` to install packages elsewhere:

```bash
# Set custom location
export TEXMFHOME=$HOME/.local/share/texmf

# Install packages to this location
./tlmgr install package-name

# This location will be used automatically when compiling
./pdflatex document.tex
```

### Project-Specific Packages

You can have different package sets for different projects:

```bash
# Project A
export TEXMFHOME=$HOME/projects/projectA/texmf
./tlmgr install special-package-for-A

# Project B
export TEXMFHOME=$HOME/projects/projectB/texmf
./tlmgr install special-package-for-B
```

## Common Workflows

### Basic Document Compilation

```bash
./pdflatex document.tex
```

### Using latexmk (Recommended)

```bash
./latexmk -pdf document.tex       # Compile to PDF
./latexmk -pdf -pvc document.tex  # Continuous preview mode
./latexmk -c                       # Clean auxiliary files
```

### Bibliography with BibTeX

```bash
./pdflatex document.tex
./bibtex document
./pdflatex document.tex
./pdflatex document.tex
```

Or use latexmk to handle this automatically:

```bash
./latexmk -pdf document.tex
```

### Finding and Installing Missing Packages

If compilation fails due to a missing package:

```bash
# Search for the package
./tlmgr search <package-name>

# Install it
./tlmgr install <package-name>

# Try compilation again
./pdflatex document.tex
```

### Viewing Documentation

```bash
./texdoc tikz
./texdoc beamer
./texdoc geometry
```

## Supported Commands

The following LaTeX commands are available and can be used via symlinks:

- **Compilers**: `pdflatex`, `latex`, `lualatex`, `xelatex`
- **Bibliography**: `bibtex`, `biber`
- **Utilities**: `makeindex`, `pdfcrop`, `latexmk`
- **Documentation**: `texdoc`
- **Package Management**: `tlmgr`
- **Utilities**: `kpsewhich`

## Environment Variables

- **TEXMFHOME**: Directory for user-installed packages (default: `~/texmf`)
- **TEXINPUTS**: Additional directories to search for input files
- **BIBINPUTS**: Additional directories to search for bibliography files

## Troubleshooting

### Missing Package Error

If you get an error like "File 'package.sty' not found":

```bash
./tlmgr search package
./tlmgr install package
```

### Permission Issues

The container runs with your user permissions, so ensure you have write access to:
- Your document directory
- `$TEXMFHOME` (default `~/texmf`)

### Finding Package Locations

```bash
# Show where TEXMFHOME is set
./texlive.sif kpsewhich -var-value TEXMFHOME

# Find a specific file
./texlive.sif kpsewhich article.cls
```

### Updating tlmgr Itself

```bash
./tlmgr update --self
```

## Advanced Usage

### Interactive Shell

```bash
apptainer shell texlive.sif
# Now you're inside the container
Apptainer> pdflatex document.tex
Apptainer> exit
```

### Binding Custom Directories

```bash
apptainer exec --bind /data:/data texlive.sif pdflatex /data/document.tex
```

### Using with Make

Create a `Makefile`:

```makefile
LATEX = ./pdflatex
BIBTEX = ./bibtex

document.pdf: document.tex document.bib
	$(LATEX) document
	$(BIBTEX) document
	$(LATEX) document
	$(LATEX) document

clean:
	rm -f *.aux *.log *.bbl *.blg *.out
```

## Tips and Best Practices

1. **Use latexmk**: It automatically runs LaTeX the correct number of times and handles bibliography compilation.

2. **Keep packages in version control**: If working on a shared project, consider committing your `TEXMFHOME` to git so everyone has the same packages.

3. **Periodic updates**: Occasionally update tlmgr and packages:
   ```bash
   ./tlmgr update --self
   ./tlmgr update --all
   ```

4. **Document your dependencies**: Keep a list of packages you've installed:
   ```bash
   ./tlmgr list --only-installed > packages.txt
   ```

5. **Use environment variables**: Set `TEXMFHOME` in your shell profile for consistency.

## Size Optimization

The container is already optimized for size, but if you need to reduce it further:

- The Alpine base is minimal (~1.5-2 GB with full TeXLive)
- User-installed packages go to `TEXMFHOME`, not in the container
- The container itself remains unchanged as you add packages

## Sharing Your Container

You can share the SIF file with colleagues:

```bash
# Copy to shared location
cp texlive.sif /shared/tools/

# Others can use it immediately
cd /shared/tools
./texlive.sif pdflatex document.tex
```

## License

This container definition is provided as-is. TeXLive itself is under various open-source licenses. See the TeXLive documentation for details.

## Contributing

Feel free to modify the definition file to add:
- Additional tools (e.g., ImageMagick, Inkscape)
- Python packages for LaTeX utilities
- Custom scripts

## Support

For issues with:
- **Apptainer**: Check the [Apptainer documentation](https://apptainer.org/docs/)
- **TeXLive**: Check the [TeXLive documentation](https://tug.org/texlive/)
- **Specific packages**: Use `./texdoc package-name`
