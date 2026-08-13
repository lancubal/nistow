# nistow

A CLI dotfiles manager written in Nim, inspired by GNU Stow.

## Features

- Scans application dotfile folders recursively.
- Creates symlinks in target directory (defaults to `$HOME`).
- Supports `--simulate` (`-s`) to preview changes without modifying the filesystem.
- Supports `--unstow` (`-u`) to remove created symlinks.
- Supports `--force` (`-f`) to override existing links/files.

## Requirements

- [Nim](https://nim-lang.org/) (2.0 or higher)

## Usage & Examples

### Build
```bash
nim c -d:release nistow.nim
```

### 1. Simulate stowing a dotfile directory
```bash
./nistow --app=/path/to/dotfiles/i3 --dest=/home/user --verbose --simulate
```

### 2. Stow an application's dotfiles
```bash
./nistow --app=/path/to/dotfiles/i3 --dest=/home/user --verbose
```

### 3. Unstow (remove symlinks)
```bash
./nistow --app=/path/to/dotfiles/i3 --dest=/home/user --verbose --unstow
```

---

## Acknowledgements

This project was developed based on the article [Day 06: nistow](https://xmonader.github.io/nimdays/day06_nistow.html) by Ahmed Al-Ghamdi (xmonader) from the *NimDays* series.
