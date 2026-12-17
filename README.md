<!-- LOGOS AND HEADER -->
<h1 align="center">
  <br>
  <a href="https://www.bsc.es/">
    <img src="source/Logos/bsc_280.png" alt="Barcelona Supercomputing Center" height="60px">
  </a>
  <a href="https://www.bsc.es/research-and-development/software-and-apps/software-list/comp-superscalar/">
    <img src="source/Logos/logo_compss.png" alt="COMP Superscalar" height="60px">
  </a>
  <br>
  <br>
  COMPSs Documentation
  <br>
</h1>

<h3 align="center">Component Superscalar framework and programming model for HPC.</h3>

<p align="center"><b>
    <a href="https://compss-doc.readthedocs.io/en/stable/index.html">Website</a>
    <a href="https://github.com/bsc-wdc/compss-doc">Releases</a>
    <a href="https://bit.ly/bsc-wdc-community">Slack</a>
</b></p>

COMP Superscalar (COMPSs) is a programming model which aims to ease the
development of applications for distributed infrastructures, such as Clusters,
Grids and Clouds. COMP Superscalar also features a runtime system that exploits
the inherent parallelism of applications at execution time.

This repository contains the COMPSs documentation ready to be built into
html (with/for the readTheDocs format).

## Where This Documentation Is Published

| Build                    | URL                                            |
|--------------------------|------------------------------------------------|
| Stable — tracks `master` | <https://compss-doc.readthedocs.io/en/stable/> |
| Latest                   | <https://compss-doc.readthedocs.io/en/latest/> |

## Repository Layout

```text
documentation/
├── source/               # The documentation itself (RST pages, images, notebooks)
│   ├── Sections/         # One numbered folder per major section
│   └── conf.py           # Sphinx configuration
├── doc/                  # Build requirements (pip)
├── scripts/              # Build and environment shell scripts
├── build/                # Generated output (created by builds, not committed)
└── Makefile             # Sphinx make targets
```

### Build Scripts

| Script                            | Purpose                                                                        |
|-----------------------------------|--------------------------------------------------------------------------------|
| `scripts/build.sh`                | Full local build (HTML + spelling + PDF). Creates the virtualenv on first run. |
| `scripts/clean.sh`                | Removes the virtualenv, the builds and the temporary files.                    |
| `scripts/create_venv.sh`          | Creates the `documentation-builder` virtualenv.                                |
| `scripts/install_dependencies.sh` | Installs the Python requirements into the virtualenv.                          |
| `scripts/create_conda.sh`         | Creates the conda environment (alternative to the virtualenv).                 |
| `scripts/activate_conda.sh`       | Activates the conda environment.                                               |
| `scripts/build_with_conda.sh`     | Builds the documentation using the conda environment.                          |

## Documentation Contents

| #  | Section                      | What you will find                                              |
|----|------------------------------|-----------------------------------------------------------------|
| 00 | Quickstart                   | Installing COMPSs and creating your first application           |
| 01 | Installation & Configuration | Dependencies, installation, configuration and post-installation |
| 02 | Application Development      | Developing COMPSs applications in Java, Python, C and R         |
| 03 | Execution                    | Executing COMPSs applications                                   |
| 04 | Ecosystem                    | Tools for monitoring and measuring performance                  |
| 05 | Sample Applications          | Example applications in Java, Python, C/C++ and R               |
| 06 | PyCOMPSs Notebooks           | PyCOMPSs tutorial notebooks                                     |
| 07 | Troubleshooting              | Answers to the most common issues                               |
| 08 | Tutorial                     | Seven guided tutorials on COMPSs usage                          |
| 09 | Success Stories              | Research fields where COMPSs is used successfully               |

## Building Locally

```bash
./scripts/build.sh
```

Then open `build/html/index.html`. The full workflow — branching, reviewing,
merging and publishing — lives in [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing

All contributions follow the issue-first workflow described in
[CONTRIBUTING.md](CONTRIBUTING.md): open a GitLab issue, create the branch and
merge request from it, edit, build, and merge when CI is green.

# Contact

:envelope: COMPSs Support <support-compss@bsc.es> :envelope:

Workflows and Distributed Computing Group (WDC)

Department of Computer Science (CS)

Barcelona Supercomputing Center (BSC)
