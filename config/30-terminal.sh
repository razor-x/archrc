# Shell

## Atuin
AddPackage atuin # Magical shell history

## Bash
AddPackage bash-completion # Programmable completion for the bash shell

## Fish
AddPackage fish # Smart and user friendly shell intended mostly for interactive use
AddPackage fisher # A package manager for the fish shell

## nushell
AddPackage nushell # A new type of shell

## Zsh
AddPackage zsh # A very advanced and programmable command interpreter (shell) for UNIX
AddPackage zsh-completions # Additional completion definitions for Zsh

# Core

## TUI
AddPackage broot # Fuzzy Search + tree + cd
AddPackage gitui # Blazing fast terminal-ui for git written in Rust
AddPackage glow # Command-line markdown renderer
AddPackage neovim # Fork of Vim aiming to improve user experience, plugins, and GUIs
AddPackage presenterm # A markdown terminal slideshow tool
AddPackage tmux # Terminal multiplexer
AddPackage yazi # Blazing fast terminal file manager written in Rust, based on async I/O
AddPackage zellij # A terminal multiplexer

## Recoding
AddPackage asciinema # Record and share terminal sessions
AddPackage vhs # A tool for recording terminal GIFs
AddPackage --foreign asciinema-agg-bin # asciinema gif generator (binary version)

## Tools
AddPackage bat # Cat clone with syntax highlighting and git integration
AddPackage bat-extras # Bash scripts that integrate bat with various command line tools
AddPackage eza # A modern replacement for ls (community fork of exa)
AddPackage fd # Simple, fast and user-friendly alternative to find
AddPackage figlet # A program for making large letters out of ordinary text
AddPackage fzf # Command-line fuzzy finder
AddPackage less # A terminal based program for viewing text files
AddPackage moreutils # A growing collection of the unix tools that nobody thought to write thirty years ago
AddPackage ponysay # Cowsay reimplementation for ponies
AddPackage ripgrep # A search tool that combines the usability of ag with the raw speed of grep
AddPackage ripgrep-all # rga: ripgrep, but also search in PDFs, E-Books, Office documents, zip, tar.gz, etc.
AddPackage sd # Intuitive find & replace
AddPackage tree # A directory listing program displaying a depth indented list of files
AddPackage zoxide # A smarter cd command for your terminal

## Documents
AddPackage biber # A Unicode-capable BibTeX replacement for biblatex users
AddPackage poppler # PDF rendering library based on xpdf 3.0
AddPackage texlive-meta # Metapackage to install TeX Live
AddPackage --foreign pandoc-bin # Conversion between documentation formats

## Graphics
AddPackage imagemagick # An image viewing/manipulation program
AddPackage pastel # A command-line tool to generate, analyze, convert and manipulate colors
AddPackage resvg # SVG rendering library and CLI

## Documentation
AddPackage man-db # A utility for reading man pages
AddPackage man-pages # Linux man pages
AddPackage navi # An interactive cheatsheet tool for the command-line
AddPackage tealdeer # A fast tldr client in Rust

## Language
AddPackage dictd # Online dictionary client and server
AddPackage --foreign wordnet-dictd # Wordnet dictd files
cat >>"$(GetPackageOriginalFile dictd /etc/dict/dictd.conf)" <<'EOF'
database wn {
	data /usr/share/dictd/wn.dict.dz
	index /usr/share/dictd/wn.index
}
EOF
SystemdEnable dictd.service

## Data
AddPackage curl # command line tool and library for transferring data with URLs
AddPackage fq # Tool, language and decoders for inspecting binary data
AddPackage fx # Command-line tool and terminal JSON viewer
AddPackage go-yq # Portable command-line YAML processor
AddPackage jq # Command-line JSON processor
AddPackage jaq # A jq clone focussed on correctness, speed, and simplicity
AddPackage wget # Network utility to retrieve files from the web
AddPackage xh # Friendly and fast tool for sending HTTP requests

## Git
AddPackage git # the fast distributed version control system
AddPackage git-delta # Syntax-highlighting pager for git and diff output
AddPackage git-lfs # Git extension for versioning large files
AddPackage github-cli # The GitHub CLI
AddPackage worktrunk # CLI for Git worktree management, designed for parallel AI agent workflows

## GPG
AddPackage gnupg # Complete and free implementation of the OpenPGP standard
AddPackage pinentry # Collection of simple PIN or passphrase entry dialogs which utilize the Assuan protocol

## Archivers
AddPackage 7zip # File archiver for extremely high compression
AddPackage ouch # A command line utility for easily compressing and decompressing files and directories
AddPackage unrar-free # Free utility to extract files from RAR archives
AddPackage unzip # For extracting and viewing files in .zip archives
AddPackage zip # Compressor/archiver for creating and modifying zipfiles
AddPackage zlib # Compression library implementing the deflate compression method found in gzip and PKZIP

# Sysadmin

## Configuration
AddPackage chezmoi # Manage your dotfiles across multiple machines
AddPackage --foreign aconfmgr-git # A configuration manager for Arch Linux
AddPackage --foreign xdg-ninja # A shell script which checks your $HOME for unwanted files and directories

# Monitoring
AddPackage dua-cli # A tool to conveniently learn about the disk usage of directories, fast!
AddPackage dust # A more intuitive version of du in rust
AddPackage procs # A modern replacement for ps written in Rust
AddPackage zenith # Terminal system monitor with histograms

## Hardware
AddPackage acpi # Client for battery, power, and thermal readings
AddPackage caligula # A user-friendly, lightweight TUI for disk imaging
AddPackage efivar # Tools and libraries to work with EFI variables
AddPackage gptfdisk # A text-mode partitioning tool that works on GUID Partition Table (GPT) disks
AddPackage lsof # Lists open files for running Unix processes
AddPackage ntfsprogs # NTFS userspace utilities
AddPackage usbutils # A collection of USB tools to query connected USB devices

## Network
AddPackage bind # A complete, highly portable implementation of the DNS protocol
AddPackage caddy # Fast web server with automatic HTTPS
AddPackage dnssec-tools # libval & dnssec management tools
AddPackage inetutils # A collection of common network programs
AddPackage openbsd-netcat # TCP/IP swiss army knife. OpenBSD variant.
AddPackage openssl # The Open Source toolkit for Secure Sockets Layer and Transport Layer Security
AddPackage rclone # rsync for cloud storage
AddPackage rsync # A fast and versatile file copying tool for remote and local files
AddPackage traceroute # Tracks the route taken by packets over an IP network
AddPackage whois # Intelligent WHOIS client
AddPackage wol # Wake-on-LAN magic packet sender

## Devices
if "${has_bluetooth:?}"; then
  AddPackage bluetui # TUI for managing Bluetooth devices
fi

if "${has_wifi:?}"; then
  AddPackage impala # TUI for managing Wi-Fi
fi

AddPackage wiremix # A simple TUI audio mixer for PipeWire
