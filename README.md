# zynthian-packages

This repository is the official zynthian package catalog. Each package is a folder with its metadata (`info.yml`),
its images (`Art/`) and, usually, a script that installs it. The zynthian web configuration tool (Library->Packages) reads this catalog to list, install, update and remove packages.

+ Browse the catalog with [this tool](https://zynthian.github.io/zynthian-packages/). Link a category by adding
  its name to the URL, e.g. [#soundfonts](https://zynthian.github.io/zynthian-packages/#soundfonts).
+ Contributors add or update packages by sending **pull requests** to this repository.
+ No package data is stored here. The data (sounds, plugins, widgets...) lives elsewhere: a GitHub repository, a
  GitHub release, or any other storage service.
+ `packages.json` (the catalog index used by the browse tool) is regenerated automatically after each merge into
  `main`. Don't edit it by hand.

## Contents

1. [Catalog layout](#catalog-layout)
2. [info.yml](#infoyml)
3. [How webconf handles a package](#how-webconf-handles-a-package)
4. [Choosing how to write the package](#choosing-how-to-write-the-package)
5. [The library: zynpackage_lib.sh](#the-library-zynpackage_libsh)
6. [Custom scripts and custom commands](#custom-scripts-and-custom-commands)
7. [Versions and updates](#versions-and-updates)
8. [Testing a package](#testing-a-package)
9. [Plugins and widgets made with the zynthian-lv2-plugin skill](#plugins-and-widgets-made-with-the-zynthian-lv2-plugin-skill)

## Catalog layout

```
<Category>/<Package>/
    Art/              images: the one named by "icon" in info.yml is shown in webconf
    info.yml          metadata (title, author, license, size, version...)
    <Package>.sh      the package script; its name MUST be the folder name + ".sh" (optional, see below)
    *.txt             optional data files of the script (e.g. the ITEMS_FILE of an archive package)
zynpackage_lib.sh     library for package scripts
zynpackage_lib_test.sh  self-test of the library
```

Categories (top folders):

| Category | Content | Usual install location |
|---|---|---|
| `IRs` | impulse responses | `$ZYNTHIAN_DATA_DIR/files/IRs` |
| `Plugins` | LV2 plugins (binaries) | `$ZYNTHIAN_PLUGINS_DIR/lv2` |
| `Samples` | sample collections | `$ZYNTHIAN_DATA_DIR/collections` |
| `Soundfonts` | sfz / sf2 instruments | `$ZYNTHIAN_DATA_DIR/soundfonts/{sfz,sf2}` |
| `Widgets` | zynthian UI widgets for an existing LV2 plugin (no binaries) | `$ZYNTHIAN_PLUGINS_DIR/lv2-widgets` |

The package name is the folder name. It is the name shown in webconf, so it can have spaces
(`Stevie Clavinet/Stevie Clavinet.sh`).

## info.yml

```yaml
title: "Stevie Clavinet"
version: "1.0.0"
icon: "Art/stevie-clavinet.jpg"
author: "Jeff Learman"
license: "CC BY 4.0"
source_url: "https://github.com/jlearman/stevie-clavinet"
size: "80MB"
content: "sfz/Pianos/Stevie Clavinet"
description: |
  Short description, shown in the package list.
  Extended description, shown in the package details. **Basic Markdown** is supported.
  - Lines starting with "- " are list items.
  - Each other line is a paragraph.
```

| Field | Required | Meaning |
|---|---|---|
| `title` | yes | name shown in webconf (default: the folder name) |
| `icon` | yes | image in `Art/` shown in webconf. For plugins and widgets: a screenshot of the widget |
| `author` | yes | author(s) of the content |
| `license` | yes | license of the content (SPDX id when possible, e.g. `GPL-3.0-or-later`, `CC-BY-4.0`) |
| `source_url` | yes | where the content comes from (repository or web page) |
| `size` | yes | **installed** size (not the download size), e.g. `"364 KB"`, `"1.4GB"` |
| `content` | recommended | where the files are installed, relative to the usual location of the category |
| `description` | yes | the first line is the short description; the rest is the extended one |
| `version` | no | version of the content. If present, webconf uses it to offer updates (see [Versions and updates](#versions-and-updates)) |
| `restart_ui` | no | `True`: the zynthian UI is restarted after installing or removing the package (default `False`) |

Quote `version` (`"4.0"`, not `4.0`): unquoted, YAML reads it as a number.

### Description format

The first line of `description` is the short description and the rest is the extended one. Webconf and the
catalog page render both with the same basic Markdown rules:

+ Each line is a paragraph. Lines starting with `- ` or `* ` are list items. There is no nesting.
+ Inline: `**bold**`, `*italic*`, `` `code` `` and `[text](https://...)`.
+ HTML is still allowed and passed through as is. A line that starts with a block tag (`<p>`, `<ul>`, `<li>`,
  `<div>`, ...) isn't wrapped in a paragraph, so don't put a block tag in the middle of a Markdown line.

Write it as a YAML block (`description: |`), so every line of the file is a line of the description. In a quoted
string (`"..."`), YAML joins single line breaks with a space, so separate paragraphs and list items with blank
lines there.

## How webconf handles a package

Webconf looks for `<Package>.sh` in the package folder:

+ **No script** (most `Samples`): webconf downloads
  `https://os.zynthian.org/packages/<Category>/<Package>.tar.xz` and extracts it into
  `$ZYNTHIAN_DATA_DIR/collections` (the archive must contain the `<Package>/` folder). Uninstall removes
  `collections/<Package>`. Upload the archive to `os.zynthian.org` before sending the pull request.
+ **Script**: webconf runs `bash "<Package>.sh" <command>` as root, from the webconf service, with the zynthian
  environment (`$ZYNTHIAN_DIR`, `$ZYNTHIAN_DATA_DIR`, `$ZYNTHIAN_PLUGINS_DIR`, `$ZYNTHIAN_CONFIG_DIR`,
  `$MACHINE_HW_NAME`...). Use these variables directly. Don't hardcode `/zynthian/...` and don't add fallback
  values: if a variable is missing, the environment needs fixing, not the script.

The script commands:

| Command | Required | What it must do | Output read by webconf |
|---|---|---|---|
| `install` | yes | install the package, replacing any installed copy | ignored (it is the log) |
| `uninstall` | yes | remove what `install` installed | ignored |
| `installed` | yes | check whether the package is installed | first line: `installed` or anything else (e.g. `not installed`) |
| `git_version` | no | current version of the remote content (e.g. last commit) | first line: the version, or nothing |
| `git_repo` | no | URL of the content's repository | the URL |

Webconf doesn't check the exit status of `install` and `uninstall`. Success is decided by running `installed`
afterwards, so `installed` must check what was actually installed.

After a successful install, webconf records the package in `$ZYNTHIAN_CONFIG_DIR/packages/<Category>/<Package>/`
(a copy of the catalog folder, with the `git_version` output added to `info.yml`). That record is what webconf
shows as "installed" and compares with the catalog to offer an update. An **update** runs `uninstall` and then
`install`, with the catalog's current script.

Webconf pulls this catalog (`git pull` in `$ZYNTHIAN_DIR/zynthian-packages`) when the Extra Packages page is
force-reloaded (Ctrl+F5), so a merged pull request reaches a zynthian without a system update.

## Choosing how to write the package

| The package... | Write |
|---|---|
| is an LV2 plugin whose GitHub CI publishes `<symbol>-lv2-<arch>.tar.gz` in releases | library, `PACKAGE_TYPE="lv2_plugin"` |
| is a zynthian widget bundle (`*.zyngui.lv2`) kept in a GitHub repository | library, `PACKAGE_TYPE="lv2_widget"` |
| is a GitHub repository (or one of its folders) that is installed as it is | library, `PACKAGE_TYPE="github_clone"` |
| is one or more archives (`.tar.xz`, `.tar.gz`, `.zip`) extracted somewhere | library, `PACKAGE_TYPE="archive"` |
| is one of the above but needs an extra step (rename, move, clean up) | library + [hooks](#hooks) |
| doesn't fit any type, or needs checks the library doesn't do | [custom script](#custom-scripts-and-custom-commands) (it can still use parts of the library) |
| is a sample collection: a `<Package>.tar.xz` on `os.zynthian.org` extracted into `collections` | no script |

Prefer the library: the scripts are a few lines long, behave the same way and get fixes for free.

## The library: zynpackage_lib.sh

A package script that uses the library sources it, sets its variables, optionally defines hooks or redefines
functions, and calls `zynpackage_main` last:

```bash
#!/bin/bash
# Package script of <Package>: <what it installs and from where>.
# It uses the zynthian-packages library, so it needs the catalog at $ZYNTHIAN_DIR/zynthian-packages.

source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

PACKAGE_TYPE="..."
# variables of the type

zynpackage_main "$@"
```

`zynpackage_main` implements the five commands: `install`, `uninstall` and `installed` run the functions of
`PACKAGE_TYPE` (`<type>_install`, `<type>_uninstall`, `<type>_is_installed`), and `git_version` and `git_repo` are
generic. The header of `zynpackage_lib.sh` lists every variable.

Common variables:

| Variable | Meaning |
|---|---|
| `PACKAGE_TYPE` | `lv2_plugin`, `lv2_widget`, `github_clone` or `archive` |
| `GITHUB` | `owner/repo` of the GitHub repository (required by `lv2_plugin`, `lv2_widget`, `github_clone`; optional for `archive`) |
| `VERSION` | release tag (`vX.Y.Z`) to install, or `""` for the latest content. Set it together with `version` in `info.yml` (see [Versions and updates](#versions-and-updates)) |

### lv2_plugin

Installs the LV2 bundle built by the plugin's GitHub CI. It downloads `<SYMBOL>-lv2-<arch>.tar.gz` (`arch` is
`x86_64` or `arm64`) from the release `VERSION`, or from the rolling `latest` prerelease when `VERSION` is empty,
and extracts it into `$ZYNTHIAN_PLUGINS_DIR/lv2`. Then it enables the plugin in the engines DB
(`zyngine_tool.py -r ENABLE <PLUGIN_URI>`, which regenerates the DB first if the plugin isn't in it).

```bash
PACKAGE_TYPE="lv2_plugin"
GITHUB="riban-bw/zyntuner"
VERSION="v0.3.0"                # release tag, or "" for the latest build
SYMBOL="zyntuner"               # bundle zyntuner.lv2, assets zyntuner-lv2-<arch>.tar.gz
PLUGIN_URI="urn:riban:tuner"
```

### lv2_widget

Installs a zynthian widget bundle (a folder `<plugin>.zyngui.lv2` with `manifest.ttl` and the widget's Python
code) for an LV2 plugin installed by other means. It clones the repository (tag `VERSION`, or the default branch
when empty), installs its `BUNDLE` folder in `$ZYNTHIAN_PLUGINS_DIR/lv2-widgets`, and touches
`$ZYNTHIAN_CONFIG_DIR/lv2.stamp` so that the UI rescans the LV2 bundles. No CI build or release asset is needed.

```bash
PACKAGE_TYPE="lv2_widget"
GITHUB="owner/tuna.zyngui"
VERSION=""                      # tag, or "" for the default branch
BUNDLE="tuna.zyngui.lv2"        # folder of the repository with the bundle
```

### github_clone

Clones a GitHub repository (tag or branch `VERSION`, or the default branch when empty) and installs it, without
`.git`, as `$DST_DIR/$DIRNAME`. With `SUBDIR`, only that folder of the repository is installed. Reinstalling
replaces the previous copy.

```bash
PACKAGE_TYPE="github_clone"
GITHUB="jlearman/stevie-clavinet"
DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sfz/Pianos"
DIRNAME="Stevie Clavinet"
# SUBDIR="sfz"                  # optional: install only this folder of the repository
```

### archive

Downloads the archives in `ARCHIVES` (`.tar.xz`, `.tar.gz` or `.zip`, chosen by the URL's extension) and extracts
them into `DST_DIR` (or into `DST_DIR/EXTRACT_SUBDIR`). The library doesn't know what an archive contains, so the
script says what it installs:

| Variable | Meaning |
|---|---|
| `ARCHIVES` | array of URLs |
| `DST_DIR` | destination folder |
| `EXTRACT_SUBDIR` | optional folder inside `DST_DIR` to extract into |
| `ITEMS` | array of what the package installs, relative to `DST_DIR`: `uninstall` removes them |
| `ITEMS_FILE` | instead of `ITEMS`: a file next to the script, one item per line (for long lists) |
| `ITEMS_PREFIX` | optional prefix added to each line of `ITEMS_FILE` (relative to `DST_DIR`) |
| `INSTALLED_ITEM` | optional item whose presence means "installed" (default: any item of the list) |

```bash
PACKAGE_TYPE="archive"
DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sfz/Drum Machines"
ARCHIVES=("https://os.zynthian.org/packages/Soundfonts/Linnoleum SFZ/Linnoleum.tar.xz")
ITEMS=("Linnoleum")
```

An archive from a GitHub release or tag sets `GITHUB` and `VERSION` (and `version` in `info.yml`), and builds the
URL from them. See the `post_install` example below.

### Hooks

`github_clone` and `archive` (and so `lv2_widget`) call these functions if the script defines them:

| Hook | When |
|---|---|
| `pre_install` | before downloading. `exit` from it to stop the install |
| `post_install` | after extracting or cloning, e.g. to rename or move what the archive contains |
| `post_uninstall` | after removing the items, e.g. to remove other files |

The install functions run with `set -e`, so a failing command inside a hook stops the install.

Example: a release zip whose top folder doesn't have the wanted name (`Soundfonts/SSO4`):

```bash
PACKAGE_TYPE="archive"
GITHUB="peastman/sso"
VERSION="v4.0"                  # release tag; "version" in info.yml
DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sfz"
ARCHIVES=("https://github.com/$GITHUB/archive/refs/tags/$VERSION.zip")
ITEMS=("SSO4")

post_install() {
    local zip_dir="sso-${VERSION#v}"   # folder at the top of the zip file
    mv "$DST_DIR/$zip_dir/Sonatina Symphonic Orchestra" "$DST_DIR/SSO4"
    rm -rf "$DST_DIR/$zip_dir"
}
```

Example: removing a file that older versions of the package installed (`Soundfonts/jRhodes3d`):

```bash
post_uninstall() {
    rm -f "$ZYNTHIAN_MY_DATA_DIR/files/Audio/Tracks/jRhodes3d-demo.mp3"
}
```

### Helper functions

The library also provides functions that a script can use in its own code:

| Function | Returns |
|---|---|
| `zynpackage_arch` | `x86_64` or `arm64` (the names used in release assets) |
| `github_release_url <file>` | URL of `<file>` in the release `VERSION` of `GITHUB` (or in the `latest` prerelease) |
| `git_repo` | `https://github.com/$GITHUB.git` |
| `zynpackage_run_hook <name>` | runs the function `<name>` if the script defines it |

## Custom scripts and custom commands

Write your own code when the package doesn't fit a library type: content from a site that isn't GitHub and isn't a
plain archive, several destinations, checks before installing (checksums, refusing to overwrite foreign files),
or an `installed` check that needs more than "this folder exists".

There are three levels, from least to most code:

1. **Hooks**: the library does the work and the script adds steps (see [Hooks](#hooks)).
2. **Redefine some commands**: source the library, set `PACKAGE_TYPE`, and redefine one of the command functions
   after sourcing. The other commands keep the library's behaviour. The command functions are `do_install`,
   `do_uninstall`, `is_installed`, `git_version` and `git_repo`. A redefinition can call the type's function and
   add to it:

   ```bash
   source $ZYNTHIAN_DIR/zynthian-packages/zynpackage_lib.sh

   PACKAGE_TYPE="archive"
   DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sf2"
   ARCHIVES=("https://example.org/MyBank.tar.xz")
   ITEMS=("MyBank.sf2")

   # Installed only if the file is complete
   is_installed() {
       if [ -s "$DST_DIR/MyBank.sf2" ]; then
           echo "installed"
       else
           echo "not installed"
       fi
   }

   zynpackage_main "$@"
   ```

3. **A standalone script**: don't source the library and implement the commands yourself. Keep the
   [contract](#how-webconf-handles-a-package): `installed` prints `installed` or `not installed` on its first
   line, `uninstall` removes everything `install` added, and `install` replaces a previous copy.

   ```bash
   #!/bin/bash
   # Package script of MyPack: <what it installs and from where>.

   DST_DIR="$ZYNTHIAN_DATA_DIR/soundfonts/sfz/Pianos"

   do_install() {
       set -ex
       mkdir -p "$DST_DIR"
       rm -rf "$DST_DIR/MyPack"
       wget -q -O- "https://example.org/MyPack.tar.xz" | tar -xJ -C "$DST_DIR"
       set +x
       echo "installed"
   }

   do_uninstall() {
       rm -rf "$DST_DIR/MyPack"
       echo "uninstalled"
   }

   is_installed() {
       if [ -d "$DST_DIR/MyPack" ]; then
           echo "installed"
       else
           echo "not installed"
       fi
   }

   case "$1" in
       install) do_install ;;
       uninstall) do_uninstall ;;
       installed) is_installed ;;
   esac
   ```

   Implement `git_version` and `git_repo` only if the package has no `version` in `info.yml` and you want webconf
   to offer updates from a git repository (`git ls-remote <url> HEAD | awk '{ print $1 }'`).

`zynpackage_main` only knows the five commands above, and webconf only calls them. Other functions in a script are
helpers for these commands.

Keep scripts plain: they download, extract, install and remove files. Don't put Python code or long inline programs
in them, and don't manage the engines DB from them, apart from the one-line `zyngine_tool.py` call that
`lv2_plugin` already makes. If something general is missing, add it to the library (with a test in
`zynpackage_lib_test.sh`) instead of repeating it in scripts.

## Versions and updates

Webconf offers an update for an installed package in these cases:

| The catalog's info.yml... | The script... | Update offered when |
|---|---|---|
| has `version` | (anything) | the catalog `version` is greater than the installed record's `version` |
| has no `version` | implements `git_version` | `git_version` output differs from the one recorded at install time |
| has no `version` | has no `git_version` (or no script) | never: only install and remove |

Notes:

+ `version` is compared as text, so keep the same format (e.g. `"0.3.0"` → `"0.4.0"`). Text comparison puts
  `"0.10.0"` before `"0.9.0"`.
+ A record installed before the package had a `version` field has no `version`, so it isn't offered the update.
  Reinstalling the package fixes that.
+ With the library, `git_version` returns the last commit of the default branch only when `VERSION` is empty.
  With a release (`VERSION` set) it returns nothing, and `version` in `info.yml` drives the updates.

So, for a package with tag releases (recommended for plugins and widgets):

1. Tag the release in the content's repository (`vX.Y.Z`; for plugins, it must match the plugin version).
2. In the package: `VERSION="vX.Y.Z"` in the script and `version: "X.Y.Z"` in `info.yml`.
3. Send the pull request. After the merge, zynthians that pull the catalog offer the update.

For a package without releases (`VERSION=""`, no `version` field): every push to the default branch of the content
repository becomes an update in webconf (through `git_version`). No pull request is needed for new content.

For a package without git (an archive on `os.zynthian.org`): upload the new archive, increase `version` in
`info.yml` and send the pull request.

## Testing a package

+ Library self-test (no network or zynthian needed): `bash zynpackage_lib_test.sh`.
+ A package script needs the zynthian environment and this catalog at `$ZYNTHIAN_DIR/zynthian-packages`. On a
  zynthian, run as root:

  ```bash
  cd "$ZYNTHIAN_DIR/zynthian-packages/<Category>/<Package>"
  bash "<Package>.sh" install && bash "<Package>.sh" installed
  bash "<Package>.sh" git_version     # empty for releases
  bash "<Package>.sh" uninstall && bash "<Package>.sh" installed
  ```

  To test a script before it is merged, copy its folder into `$ZYNTHIAN_DIR/zynthian-packages/<Category>/` on the
  zynthian (or check out your branch there), then install it from webconf. Remove the copy afterwards: once the
  package is merged, the `git pull` of a Ctrl+F5 fails while untracked files are in the way.
+ Before sending the pull request, check that `installed` reports `installed` after `install` and `not installed`
  after `uninstall`, that `size` is the installed size, and that the `icon` image exists.

## Plugins and widgets made with the zynthian-lv2-plugin skill

The [zynthian-lv2-plugin skill](https://github.com/zynthian/zynthian-ui/tree/tomita/.claude/skills/zynthian-lv2-plugin)
generates the package in the plugin or widget repository, in a `package/` folder (`info.yml`, `<Package>.sh` using
this library, `Art/` with a screenshot of the widget). It also generates `tools/package_pr.py`. That tool sets the
release in `package/` (`VERSION` and `version`), checks the release (tag on GitHub, plugin version, CI bundles) and
sends the pull request to this repository, copying `package/` to `Plugins/<Package>/` or `Widgets/<Package>/`:

```bash
tools/package_pr.py --dry-run       # update package/ and show what the PR would change
tools/package_pr.py                 # newest vX.Y.Z tag
tools/package_pr.py --latest-build  # no release: install the latest build
```

Send a new pull request only when the content of `package/` changes (a new release, a new description or image).
