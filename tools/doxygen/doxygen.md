# Guides
- [Example src](https://gitlab.com/pages/doxygen)
- [GitHub CI/CD actions](https://kylerobots.github.io/tutorials/Automatic_Documentation/)
- [Config Docs](https://www.doxygen.nl/manual/config.html#cfg_input)

# Install
windows:
```powershell
choco install doxygen.install -y
```
linux:
```bash
download tarball  # https://www.doxygen.nl/download.html
tar -xf doxygen-*.linux.bin.tar.gz
cd doxygen-*.linux.bin
sudo make
sudo make install
which doxygen
```

running `doxygen` generates hostable files at docs\doxygen

# Get going
```powershell
doxygen -g <filepath>  # creates config file default Doxyfile
doxygen -l  # to create layout file, edit it, modify  LAYOUT_FILE       = DoxygenLayout.xml, GENERATE_TREEVIEW = YES
doxygen  # run the docs generation, output at OUTPUT_DIRECTORY


# IN THIS EXAMPLE FROM ROOT OF THIS PROJECT
mkdir -p ./tools/doxygen/example-project/docs/doxygen
doxygen ./tools/doxygen/example-project/Doxyfile
start ./tools/doxygen/example-project/docs/doxygen/html/index.html
# create a latex pdf doc, needs latex + ghostscript
& ./tools/doxygen/example-project/docs/doxygen/latex/make
start ./tools/doxygen/example-project/docs/doxygen/latex/refman.pdf

# if you were to do everything relative to the project, you'd have to modify all of the contents inside
```


# Keys to set
```ini
PROJECT_NAME = c-proj
PROJECT_BRIEF = demo c-proj
OUTPUT_DIRECTORY = /temp/doxygen-docs
RECURSIVE = YES
INPUT = ./src
EXCLUDE_PATTERNS = */test/*
EXTRACT_ALL = YES
OPTIMIZE_OUTPUT_FOR_C = YES  # default is c++, so enable for raw C
HIDE_UNDOC_MEMBERS = NO
WARN_AS_ERROR = YES
LAYOUT_FILE = ./DoxygenLayout.xml
GENERATE_TREEVIEW = YES
```

# Custom Root Directory
this one uses a slightly custom DoxygenLayout.xml so that globals appear at the top easily.


# CI/CD Github Actions