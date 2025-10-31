# TeXLive Container Version Comparison

This guide helps you choose between the two available container definitions.

## Quick Decision Guide

**Choose `texlive.def` (Alpine-based) if:**
- ✅ You want a smaller container (~1.5-2 GB)
- ✅ You mainly use common LaTeX packages
- ✅ Storage space is limited
- ✅ You prefer faster builds
- ⚠️ Limited tlmgr functionality may be acceptable

**Choose `texlive-full.def` (Upstream) if:**
- ✅ You need full tlmgr functionality
- ✅ You want the latest TeXLive release
- ✅ You need access to the complete package repository
- ✅ You want the most compatible LaTeX environment
- ✅ You have sufficient storage (~4-5 GB)
- ✅ You need cutting-edge packages or features

## Detailed Comparison

### Size

| Aspect | Alpine Version | Upstream Version |
|--------|---------------|------------------|
| Base image | ~50 MB | ~50 MB |
| TeXLive installation | ~1.5-2 GB | ~4-5 GB |
| **Total size** | **~1.5-2 GB** | **~4-5 GB** |
| Build time | 10-20 minutes | 30-60 minutes |

### Features

| Feature | Alpine Version | Upstream Version |
|---------|---------------|------------------|
| Basic LaTeX compilation | ✅ Full support | ✅ Full support |
| Common packages | ✅ Included | ✅ Included |
| User-mode tlmgr | ⚠️ Limited | ✅ Full support |
| Package installation | ⚠️ May have limitations | ✅ Full access |
| Package updates | ⚠️ Limited | ✅ Full support |
| Latest packages | ⚠️ May lag behind | ✅ Up-to-date |
| Custom package repos | ❌ Not supported | ✅ Supported |
| Format generation | ⚠️ Limited | ✅ Full support |

### Package Management

#### Alpine Version (`texlive.def`)

**Pros:**
- Pre-installed packages cover most use cases
- Lightweight and fast
- Stable package versions from Alpine repos

**Cons:**
- tlmgr functionality may be limited
- Cannot access full CTAN repository via tlmgr
- May not have the absolute latest package versions
- Some advanced tlmgr features might not work

**Workaround:**
- Manually download and install packages to TEXMFHOME
- Use Alpine package manager for some packages (requires rebuilding container)

#### Upstream Version (`texlive-full.def`)

**Pros:**
- Full tlmgr with all features
- Direct access to complete CTAN repository
- Can install any LaTeX package via tlmgr
- Regular updates available
- All advanced features work

**Cons:**
- Larger container size
- Longer build time
- More disk space required

### Performance

| Aspect | Alpine Version | Upstream Version |
|--------|---------------|------------------|
| Compilation speed | Fast (same) | Fast (same) |
| Container startup | Very fast | Fast |
| Package installation | N/A (limited) | Fast |
| Initial build | Faster | Slower |

### Compatibility

| Aspect | Alpine Version | Upstream Version |
|--------|---------------|------------------|
| Standard LaTeX documents | ✅ Excellent | ✅ Excellent |
| Complex packages | ⚠️ Usually works | ✅ Always works |
| Cutting-edge features | ⚠️ May lag | ✅ Latest |
| Custom workflows | ⚠️ May need workarounds | ✅ Full support |

## Use Case Recommendations

### For Students and Basic Users

**Recommended:** Alpine Version (`texlive.def`)

**Why:**
- Smaller download and storage
- Includes all packages needed for coursework
- Faster to build and deploy
- Sufficient for papers, homework, presentations

**Typical needs met:**
- Writing papers with standard document classes
- Creating presentations with Beamer
- Basic math typesetting
- Bibliography management
- Including graphics

### For Researchers and Power Users

**Recommended:** Upstream Version (`texlive-full.def`)

**Why:**
- Need for specialized packages
- Requirement for latest features
- Want to experiment with new packages
- May need to install obscure packages

**Typical needs met:**
- Advanced mathematical typesetting
- Specialized scientific packages
- Complex diagrams (TikZ with extensions)
- Journal-specific templates
- Custom document classes

### For Collaborative Projects

**Recommended:** Upstream Version (`texlive-full.def`)

**Why:**
- Different collaborators may need different packages
- Easy to sync package requirements via tlmgr
- Can document exact package versions
- Better compatibility with different workflows

### For Production Environments

**Recommended:** Depends on requirements

**If packages are known and stable:** Alpine Version
- Faster deployment
- Smaller storage footprint
- More predictable (fixed package versions)

**If flexibility is needed:** Upstream Version
- Can adapt to changing requirements
- Easy package updates
- Full toolset available

## Migration Between Versions

If you start with one version and need to switch:

### From Alpine to Upstream

```bash
# Build the upstream version
sudo apptainer build texlive-full.sif texlive-full.def

# Update your symlinks
cd ~/bin
rm pdflatex tlmgr  # remove old symlinks
ln -s /path/to/texlive-full.sif pdflatex
ln -s /path/to/texlive-full.sif tlmgr

# Your documents will compile the same way
# Your TEXMFHOME packages remain compatible
```

### From Upstream to Alpine

```bash
# Build the Alpine version
sudo apptainer build texlive-alpine.sif texlive.def

# Update your symlinks
cd ~/bin
rm pdflatex tlmgr
ln -s /path/to/texlive-alpine.sif pdflatex
ln -s /path/to/texlive-alpine.sif tlmgr

# Note: Some packages you installed via tlmgr may not work
# Consider which packages you really need
```

## Hybrid Approach

You can have both versions installed:

```bash
# Build both
sudo apptainer build texlive-alpine.sif texlive.def
sudo apptainer build texlive-full.sif texlive-full.def

# Create separate symlinks
ln -s texlive-alpine.sif pdflatex-light
ln -s texlive-full.sif pdflatex-full

# Use as needed
./pdflatex-light simple-document.tex
./pdflatex-full complex-document.tex
```

## Recommendations by Scenario

### Scenario 1: Writing a Thesis
**Recommended:** Upstream Version
- Need for specialized packages
- Long-term project may need package updates
- May use journal templates requiring specific packages

### Scenario 2: Teaching LaTeX Course
**Recommended:** Alpine Version
- Students need simple, quick setup
- Standard examples work fine
- Smaller download for many students

### Scenario 3: CI/CD Pipeline
**Recommended:** Alpine Version
- Faster to download in CI environment
- Smaller storage costs
- Fixed package versions for reproducibility
- Can add specific packages to TEXMFHOME in repo

### Scenario 4: Personal Research Station
**Recommended:** Upstream Version
- Full flexibility for any project
- Can install packages as needed
- Storage is less of a concern on desktop

### Scenario 5: Shared Department Server
**Recommended:** Upstream Version
- Different users have different needs
- Centralized package management
- Can accommodate diverse research needs

## Testing Which Version You Need

Try the Alpine version first:

```bash
# Build Alpine version
sudo apptainer build texlive.sif texlive.def

# Test with your documents
./texlive.sif pdflatex your-document.tex

# If compilation fails due to missing packages:
# 1. Check if package can be installed via tlmgr
./texlive.sif tlmgr install missing-package

# 2. If tlmgr installation doesn't work well,
#    consider switching to upstream version
```

## Storage Considerations

### Disk Space Planning

```
Alpine Version:
- Container: 1.5-2 GB
- TEXMFHOME (user packages): 0-500 MB
- Total: ~2-2.5 GB

Upstream Version:
- Container: 4-5 GB
- TEXMFHOME (user packages): 0-500 MB
- Total: ~4.5-5.5 GB
```

### Network Considerations

```
Download sizes:
- Alpine version: ~1.5-2 GB
- Upstream version: ~4-5 GB

Build time network usage:
- Alpine version: ~500 MB (package downloads)
- Upstream version: ~4 GB (TeXLive installer)
```

## Summary

**Start with Alpine if:**
- You're new to LaTeX
- You have storage constraints
- You need quick deployment
- Your documents are relatively standard

**Choose Upstream if:**
- You need full package management
- You want maximum flexibility
- Storage is not a concern
- You're a power user or researcher

**Both versions provide:**
- ✅ Full LaTeX compilation
- ✅ Multiple engines (pdflatex, lualatex, xelatex)
- ✅ Bibliography support
- ✅ User-mode package installation (though Alpine is limited)
- ✅ Symlink functionality
- ✅ TEXMFHOME support

The main difference is the **extent of package management flexibility**, not the core LaTeX functionality.
