# Contributing to the COMPSs Documentation

This is the single source of truth for adding or changing documentation.
Follow it and your changes will reach production with zero surprises.

## In a Nutshell

Every change follows the same loop: **issue → branch → edit → build → fix → merge**.

```mermaid
flowchart TD
    A["Open a GitLab issue<br/>describing what and why"] --> B["Create branch + MR<br/>from the issue page"]
    B --> C["Edit the RST files<br/>under source/Sections/"]
    C --> D["Build locally:<br/>./scripts/build.sh"]
    D --> E{"Red lines<br/>in the output?"}
    E -- yes --> F["Fix the errors"] --> D
    E -- no --> G["Review the rendered HTML<br/>in your browser"]
    G --> H{"Happy with<br/>the result?"}
    H -- no --> C
    H -- yes --> I["Commit and push<br/>(the MR updates itself)"]
    I --> J{"More changes<br/>in this branch?"}
    J -- yes --> C
    J -- no --> K["Rebase onto master"]
    K --> L{"Conflicts?"}
    L -- yes --> M["Fix them and<br/>git rebase --continue"] --> K
    L -- no --> N["Push and let CI run"]
    N --> O{"CI green?"}
    O -- red --> C
    O -- green --> P["Merge the MR"]
    P --> Q["Issue auto-closes<br/>via Closes #N"]
    Q --> R["Publish via Jenkins<br/>(maintainers only)"]
```

## The 7-Step Checklist

1. **Open an issue** in GitLab describing what you want to change and why.
2. **Create the branch and the merge request from the issue.** GitLab links
   all three automatically.
3. **Edit** the `.rst` files under `source/Sections/`.
4. **Build locally** with `./scripts/build.sh` and fix every red line.
5. **Commit and push.** The merge request updates itself.
6. **Rebase onto master**, wait for CI to go green.
7. **Merge.** The issue closes automatically.

## Setup (Once)

Install the system dependencies (Ubuntu shown; on OpenSUSE use `zypper`
with the same packages):

```bash
sudo apt-get install python3 pandoc myspell-en
python3 -m pip install virtualenv
```

Clone and enter the repository:

```bash
git clone https://gitlab.bsc.es/wdc/compss/documentation.git
cd documentation
```

`./scripts/build.sh` creates the virtual environment on its first run. There is
nothing else to configure.

## The Issue-First Workflow

Every change starts with an issue. No exceptions.

**Why:**

- The issue board is the team's shared to-do list. If it is not written
  there, it does not exist.
- Creating the branch and the MR from the issue links all three
  automatically. GitLab does the bookkeeping for you.
- Anyone can see what is in flight. No duplicated work, no invisible
  local-only branches.

**How:**

1. Open an issue at
   <https://gitlab.bsc.es/wdc/compss/documentation/-/issues>.
2. Write what you want to change and why. One issue = one topic.
3. From the issue page, use **Create branch** or **Create merge request**.
   GitLab proposes a branch name such as `12-add-python-tricks` — accept it.
   The MR is created as a draft and linked to the issue.
4. Keep the `Closes #<issue-number>` line that GitLab pre-fills in the MR
   description. When the MR merges, the issue closes itself.

**Policy:** a branch without an issue and an open MR behind it does not
get pushed. Ever.

## Making Changes

### Where things live

```
source/Sections/
├── 00_Quickstart/
├── 01_Installation_Configuration/
├── 02_App_Development/
│   ├── 01_Java/
│   ├── 02_Python/
│   ├── 03_C/
│   └── 04_R/
├── ...
```

Each numbered section owns a directory and a matching top-level `.rst`
file (the section index). Add or modify `.rst` files inside the section
directory; remove the file and its toctree reference to delete content.

### The RST heading hierarchy (mandatory)

```
####################################
Part -- Number Signs above and below
####################################

************************************
Chapter -- Asterisks above and below
************************************

Title -- Number Signs
#####################

Subtitle -- Asterisks
*********************

Section -- Equal Signs
======================

Subsection -- Hyphens
---------------------

Subsubsection -- Circumflex
^^^^^^^^^^^^^^^^^^^^^^^^^^^

Paragraph -- Double Quotes
""""""""""""""""""""""""""
```

Use one style per level, consistently, across the whole documentation.

### Register every new file

A new file that is not referenced from its section's `toctree` will not
appear in the built documentation. After adding a file, add the reference
in the section index **immediately**, while the file is still open in your
editor. This is the most forgotten step in the whole process.

### Do not

- Add files without registering them in the toctree.
- Mix unrelated changes in the same branch.
- Skip the local build before pushing.
- Touch files outside the scope of your issue.

## Verify Before Pushing — Definition of Done

Your change is ready for merge review only when **all** of these are true:

- [ ] `./scripts/build.sh` runs to completion with **zero red lines**.
- [ ] The built HTML (`build/html/index.html`) renders your change as intended.
- [ ] Every new file is referenced from its section's toctree.
- [ ] No files outside your issue's scope were modified.

## Commits

- One logical change per commit.
- Subject line: short and imperative ("Add Python bindings page", not "update"). The body, if present, explains *why*.
- Push as often as you want. The MR picks up every push automatically.

## Merge Requests

When the work is done:

```bash
git pull --rebase origin master
```

- No conflicts → push, wait for CI, merge.
- Conflicts → fix, `git add <files>`, `git rebase --continue`, and repeat.

Merge once CI is green. The issue closes itself via the `Closes #N` line in the MR description.

## What CI Checks (and How to React)

| CI job           | Nature   | What it verifies      | If it fails                                                           |
|------------------|----------|-----------------------|-----------------------------------------------------------------------|
| `docs:html`      | Blocking | HTML build + spelling | RST syntax is probably broken. Read the log, fix locally, push again. |
| `docs:pdf`       | Blocking | PDF build (LaTeX)     | LaTeX-incompatible content. Check the log for the offending file.     |
| `docs:linkcheck` | Advisory | External links        | Fix the link if your change introduced it.                            |

The spelling build flags typos; fix them before merging.

## Publishing (Maintainers Only)

Once the MR is merged into `master`:

1. Go to the Jenkins job `compss-doc-github-mirroring`:<https://compss.bsc.es/jenkins/view/Mirrorings/job/compss-doc-github-mirroring/>
2. Click **Build with Parameters**, then **Ejecución**.

This mirrors the internal GitLab `master` branch into the public GitHub
repository. ReadTheDocs detects the update automatically and rebuilds
(usually 2–5 minutes).

## Cleaning Up

When you are done working:

```bash
./scripts/clean.sh
```

This removes the virtual environment, the built documentation and the
temporary files.
