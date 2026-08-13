import parseopt, os, strutils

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
    -f | --force    : override old links
    -a | --app      : application path to stow
    -d | --dest     : destination to stow to

  --simulate flag used to simulate on the filesystem without actual linking
  --app application directory that's compatible with the dotfiles layout.
  --dest destination to symlink files under, defaults to home dir.
"""

type
  Options* = object
    help*: bool
    version*: bool
    verbose*: bool
    simulate*: bool
    force*: bool
    app*: string
    dest*: string

proc parseCmdLine*(): Options =
  result.help = false
  result.version = false
  result.verbose = false
  result.simulate = false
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

proc main() =
  let opts = parseCmdLine()

  if opts.help:
    echo doc
    quit(0)

  if opts.version:
    echo "nistow " & NimblePkgVersion
    quit(0)

  echo "App path: ", opts.app
  echo "Dest path: ", opts.dest
  echo "Simulate: ", opts.simulate
  echo "Verbose: ", opts.verbose
  echo "Force: ", opts.force

when isMainModule:
  main()
