import parseopt, os, strformat

const
  NimblePkgVersion = "0.1.0"
  doc = """
nistow """ & NimblePkgVersion & """

  Usage:
    nistow [options]

  Options:
    -h | --help     : show help
    -v | --version  : show version
    --verbose       : verbose messages
    -s | --simulate : simulate stow operation
    -u | --unstow   : remove symlinks (unstow)
    -f | --force    : override old links
    -a | --app      : application path to stow
    -d | --dest     : destination to stow to

  --simulate flag used to simulate on the filesystem without actual linking
  --unstow flag used to remove created symlinks
  --app application directory that's compatible with the dotfiles layout.
  --dest destination to symlink files under, defaults to home dir.
"""

type
  Options* = object
    help*: bool
    version*: bool
    verbose*: bool
    simulate*: bool
    unstow*: bool
    force*: bool
    app*: string
    dest*: string

  LinkInfo* = tuple[original: string, dest: string]

proc parseCmdLine*(): Options =
  result.help = false
  result.version = false
  result.verbose = false
  result.simulate = false
  result.unstow = false
  result.force = false
  result.app = ""
  result.dest = getHomeDir()

  var p = initOptParser()
  for kind, key, val in p.getopt():
    case kind
    of cmdArgument:
      discard
    of cmdLongOption, cmdShortOption:
      case key
      of "h", "help":
        result.help = true
      of "v", "version":
        result.version = true
      of "verbose":
        result.verbose = true
      of "s", "simulate":
        result.simulate = true
      of "u", "unstow":
        result.unstow = true
      of "f", "force":
        result.force = true
      of "a", "app":
        result.app = val
      of "d", "dest":
        result.dest = val
      else:
        discard
    of cmdEnd:
      discard

proc getLinkableFiles*(appPath: string, destPath: string): seq[LinkInfo] =
  result = @[]
  let normalizedAppPath = normalizedPath(appPath)
  let normalizedDestPath = normalizedPath(destPath)

  for target in walkDirRec(normalizedAppPath):
    let relPath = relativePath(target, normalizedAppPath)
    let destFile = normalizedDestPath / relPath
    result.add((original: target, dest: destFile))

proc stow*(linkables: seq[LinkInfo], simulate: bool = true, verbose: bool = true, force: bool = false) =
  # Creates symbolic links and related directories
  for linkinfo in linkables:
    let (filepath, linkpath) = linkinfo
    if verbose:
      echo(fmt"Will link {filepath} -> {linkpath}")

    if not simulate:
      createDir(parentDir(linkpath))
      if not fileExists(linkpath) and not symlinkExists(linkpath):
        createSymlink(filepath, linkpath)
      else:
        if force:
          removeFile(linkpath)
          createSymlink(filepath, linkpath)
        else:
          if verbose:
            echo(fmt"Skipping linking {filepath} -> {linkpath}")

proc unstow*(linkables: seq[LinkInfo], simulate: bool = true, verbose: bool = true) =
  # Removes symbolic links created by stow
  for linkinfo in linkables:
    let (filepath, linkpath) = linkinfo

    if symlinkExists(linkpath) or fileExists(linkpath):
      if verbose:
        echo(fmt"Will remove link {linkpath} -> {filepath}")
      if not simulate:
        removeFile(linkpath)
    else:
      if verbose:
        echo(fmt"Skipping removal, link does not exist: {linkpath}")

proc main() =
  let opts = parseCmdLine()

  if opts.help:
    echo doc
    quit(0)

  if opts.version:
    echo "nistow " & NimblePkgVersion
    quit(0)

  if opts.app == "":
    echo "Error: --app is required."
    quit(1)

  let linkables = getLinkableFiles(opts.app, opts.dest)

  if opts.unstow:
    unstow(linkables, opts.simulate, opts.verbose)
  else:
    stow(linkables, opts.simulate, opts.verbose, opts.force)

when isMainModule:
  main()
