#ln -s ~/.config/zshrc/.zshrc ~/.zshrc

# set Editor to Neovim
export EDITOR=nvim
# lazysql sql_editor
export SQL_EDITOR=nvim
export SQL_TERMINAL=zsh

# Homebrew
export PATH="/opt/homebrew/bin:$PATH"

# Starship prompt
export STARSHIP_CONFIG="$HOME/.config/starship.toml"

# Rust/Cargo
export PATH="$HOME/.cargo/bin:$PATH"

# Go
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin

# Neovim Mason
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"

# Java
export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"

# Android
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH
export PATH=$ANDROID_HOME/emulator:$PATH
export PATH=$ANDROID_HOME/platform-tools:$PATH
export NDK_HOME="$ANDROID_HOME/ndk/27.0.12077973"

# Ruby
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
export PATH="/opt/homebrew/lib/ruby/gems/3.3.0/bin:$PATH"

# Flutter
export PATH="$HOME/development/flutter/bin:$PATH"
export PATH="$PATH":"$HOME/.pub-cache/bin"

# MySQL Client
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"

# Bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Aspire CLI
export PATH="$HOME/.aspire/bin:$PATH"

# Tmuxifier
export PATH="$HOME/.tmuxifier/bin:$PATH"

# History configuration
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

# Locale
export LC_ALL=en_US.UTF-8

# Obsidian Vault
export VAULT_DIR="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/rubenmtztanahara"

# LaTeX paths
export PATH="/usr/local/texlive/2024/bin/x86_64-darwin:$PATH"
export MANPATH="/usr/local/texlive/2024/texmf-dist/doc/man:$MANPATH"
export INFOPATH="/usr/local/texlive/2024/texmf-dist/doc/info:$INFOPATH"

# Zsh plugins
source $HOMEBREW_PREFIX/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -o interactive ]] && source $HOMEBREW_PREFIX/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Local environment
. "$HOME/.local/bin/env"

# git split diffs
function gd() {
  if [ -n "$1" ]; then
    git diff "$1" | git-split-diffs --color | less -RFX
  else
    git diff | git-split-diffs --color | less -RFX
  fi
}

# Directory management
function mkd() {
  mkdir -p "$@" && cd "$_";
}

# Document management
function epub2pdf() {
  if [ -f "$1" ]; then
    output="${1%.epub}.pdf"
    echo "Converting $1 to $output..."
    ebook-convert "$1" "$output" && zathura "$output"
  else
    echo "File not found: $1"
    echo "Usage: epub2pdf <file.epub>"
  fi
}

# Quick EPUB to PDF without opening
function epub2pdf-only() {
  if [ -f "$1" ]; then
    output="${1%.epub}.pdf"
    echo "Converting $1 to $output..."
    ebook-convert "$1" "$output"
  else
    echo "File not found: $1"
    echo "Usage: epub2pdf-only <file.epub>"
  fi
}

# Convert presenterm markdown to pandoc-compatible PDF
function presenterm2pdf() {
  if [ ! -f "$1" ]; then
    echo "File not found: $1"
    echo "Usage: presenterm2pdf <file.md> [--only]"
    return 1
  fi

  local input="$1"
  local temp_md="/tmp/presenterm_converted_$(basename "$input")"
  local temp_dir="/tmp/presenterm_diagrams_$$"
  local output="${input%.md}.pdf"
  local only_convert=false

  # Check for --only flag
  if [ "$2" = "--only" ]; then
    only_convert=true
  fi

  # Create temp directory for diagrams
  mkdir -p "$temp_dir"

  echo "Converting presenterm markdown to pandoc format..."

  # First pass: Extract and render diagrams
  echo "  → Detecting and rendering diagrams..."
  awk -v temp_dir="$temp_dir" '
    BEGIN {
      diagram_num = 0
      in_diagram = 0
    }

    /^```(mermaid|d2|typst)/ {
      in_diagram = 1
      # Extract diagram type
      line = $0
      gsub(/^```/, "", line)
      gsub(/ .*$/, "", line)
      diagram_type = line
      diagram_num++
      diagram_file = temp_dir "/diagram_" diagram_num
      diagram_content = ""
      print "    • Found " diagram_type " diagram #" diagram_num > "/dev/stderr"
      next
    }

    in_diagram && /^```$/ {
      in_diagram = 0

      # Save diagram content to file and render
      if (diagram_type == "d2") {
        output_file = diagram_file ".d2"
        print diagram_content > output_file
        close(output_file)
        cmd = "d2 --theme=200 \"" diagram_file ".d2\" \"" diagram_file ".png\" 2>&1"
        result = system(cmd)
        if (result == 0) {
          print "    ✓ Rendered D2 diagram" > "/dev/stderr"
        }
      } else if (diagram_type == "typst") {
        output_file = diagram_file ".typ"
        print diagram_content > output_file
        close(output_file)
        cmd = "typst compile \"" diagram_file ".typ\" \"" diagram_file ".png\" 2>&1"
        result = system(cmd)
        if (result == 0) {
          print "    ✓ Rendered Typst formula" > "/dev/stderr"
        }
      } else if (diagram_type == "mermaid") {
        output_file = diagram_file ".mmd"
        print diagram_content > output_file
        close(output_file)
        cmd = "mmdc -i \"" diagram_file ".mmd\" -o \"" diagram_file ".png\" -b transparent 2>&1"
        result = system(cmd)
        if (result == 0) {
          print "    ✓ Rendered Mermaid diagram" > "/dev/stderr"
        }
      }

      # Output image reference with width constraint
      print "![Diagram](" diagram_file ".png){ width=90% }"
      print ""
      next
    }

    in_diagram {
      if (diagram_content != "") diagram_content = diagram_content "\n"
      diagram_content = diagram_content $0
      next
    }

    { print }
  ' "$input" > "$temp_md.stage1"

  # Second pass: Process the markdown file to remove presenterm-specific syntax
  awk '
    # Track if we are in a code block
    /^```/ {
      if (!in_code) {
        in_code = 1
        in_latex = 0
        # Check if this is a latex block
        if ($0 ~ /```latex/) {
          in_latex = 1
          print "$$"  # Open LaTeX display math
          next
        }
        # Remove presenterm attributes from code blocks
        gsub(/ \+[^ ]+/, "", $0)
        # Remove dynamic highlighting {1-4|6-10|all}
        gsub(/ \{[^}]*\}/, "", $0)
      } else {
        if (in_latex) {
          # Close the LaTeX block with $$
          print "$$"
          print ""  # Add blank line after
          in_latex = 0
        }
        in_code = 0
      }
      if (!in_latex) print $0
      next
    }

    # Handle content inside code blocks
    in_code && !in_latex {
      # Remove lines that start with "# " (presenterm hidden lines)
      if ($0 ~ /^# /) next
      print $0
      next
    }

    # Handle LaTeX content
    in_latex {
      # Remove \[ and \] delimiters, keep the formula content
      gsub(/^\\?\[[ ]*/, "")
      gsub(/[ ]*\\?\]$/, "")
      # Remove double backslashes if any
      gsub(/\\\\([a-zA-Z])/, "\\1")
      if ($0 != "") print $0
      next
    }

    # Remove presenterm-specific comments
    /<!-- (pause|end_slide|jump_to_middle|column_layout|column:|reset_layout) -->/ { next }
    /<!-- (pause|end_slide|jump_to_middle|reset_layout)$/ { next }
    /<!-- column_layout:/ { next }
    /<!-- column:/ { next }

    # Fix quadruple backticks to triple
    { gsub(/````/, "```") }

    # Print all other lines
    { print }
  ' "$temp_md.stage1" > "$temp_md"

  rm "$temp_md.stage1"

  echo "Generating PDF from converted markdown..."
  pandoc "$temp_md" -o "$output" \
    --pdf-engine=xelatex \
    -V geometry:margin=1in \
    -V colorlinks=true \
    -V linkcolor=blue \
    -V urlcolor=blue \
    --syntax-highlighting=tango

  if [ $? -eq 0 ]; then
    echo "PDF created: $output"

    # Clean up temp files
    rm "$temp_md"
    rm -rf "$temp_dir"

    if [ "$only_convert" = false ]; then
      zathura "$output"
    fi
  else
    echo "Error: PDF conversion failed"
    echo "Temp file saved at: $temp_md"
    echo "Diagrams saved at: $temp_dir"
    return 1
  fi
}

# Markdown to PDF with Zathura
function md2pdf() {
  if [ -f "$1" ]; then
    output="${1%.md}.pdf"
    echo "Converting $1 to $output..."
    pandoc "$1" -o "$output" \
      -f markdown+mark \
      --resource-path="$(dirname "$1")" \
      --lua-filter="$HOME/.config/pandoc/obsidian.lua" \
      --pdf-engine=xelatex \
      -V geometry:margin=1in \
      -V colorlinks=true \
      -V linkcolor=blue \
      -V urlcolor=blue \
      --syntax-highlighting=tango \
      && zathura "$output"
  else
    echo "File not found: $1"
    echo "Usage: md2pdf <file.md>"
  fi
}

# Quick Markdown to PDF without opening
function md2pdf-only() {
  if [ -f "$1" ]; then
    output="${1%.md}.pdf"
    echo "Converting $1 to $output..."
    pandoc "$1" -o "$output" \
      -f markdown+mark \
      --resource-path="$(dirname "$1")" \
      --lua-filter="$HOME/.config/pandoc/obsidian.lua" \
      --pdf-engine=xelatex \
      -V geometry:margin=1in \
      -V colorlinks=true \
      -V linkcolor=blue \
      -V urlcolor=blue \
      --syntax-highlighting=tango
  else
    echo "File not found: $1"
    echo "Usage: md2pdf-only <file.md>"
  fi
}

# Hot-reload Markdown to PDF with Zathura
function md2pdf-watch() {
  if [ ! -f "$1" ]; then
    echo "File not found: $1"
    echo "Usage: md2pdf-watch <file.md>"
    return 1
  fi

  local input="$1"
  local output="${input%.md}.pdf"
  local temp_output="${output%.pdf}.tmp.pdf"

  # Initial conversion
  echo "Initial conversion: $input -> $output"
  pandoc "$input" -o "$output" \
    --pdf-engine=xelatex \
    -V geometry:margin=1in \
    -V colorlinks=true \
    -V linkcolor=blue \
    -V urlcolor=blue \
    --syntax-highlighting=tango

  # Open in Zathura
  zathura "$output" &
  local zathura_pid=$!

  echo "Watching $input for changes... (Ctrl+C to stop)"
  echo "Zathura PID: $zathura_pid"

  # Trap to cleanup on exit
  trap "kill $zathura_pid 2>/dev/null; rm -f '$temp_output'; exit" INT TERM

  # Watch for changes with atomic file operations (Zathura auto-detects file changes)
  echo "$input" | entr -p sh -c "
    pandoc '$input' -o '$temp_output' \
      --pdf-engine=xelatex \
      -V geometry:margin=1in \
      -V colorlinks=true \
      -V linkcolor=blue \
      -V urlcolor=blue \
      --syntax-highlighting=tango && \
    mv '$temp_output' '$output' && \
    sleep 0.2 && \
    echo '✓ PDF updated: $(date +%H:%M:%S)' || \
    echo '✗ PDF update failed: $(date +%H:%M:%S)'
  "

  # Cleanup on normal exit
  kill $zathura_pid 2>/dev/null
  rm -f "$temp_output"
}

# Alternative: use latexmk for hot reload (more reliable on some systems)
function md2pdf-watch-latexmk() {
  if [ ! -f "$1" ]; then
    echo "File not found: $1"
    echo "Usage: md2pdf-watch-latexmk <file.md>"
    return 1
  fi

  local input="$1"
  local output="${input%.md}.pdf"
  local tex_file="${input%.md}.tex"

  echo "Converting to LaTeX and starting continuous preview..."

  # Do initial conversion to ensure PDF exists
  pandoc "$input" -o "$tex_file" --to=latex
  latexmk -pdf "$tex_file"

  # Start watching for changes
  echo "$input" | entr -r sh -c "
    pandoc '$input' -o '$tex_file' --to=latex && \
    latexmk -pdf -pvc -view=none '$tex_file'
  " &

  # Wait for PDF to exist before launching Zathura
  while [ ! -f "$output" ]; do
    sleep 0.5
  done

  zathura "$output" &

  wait
}

eval "$(starship init zsh)"

# FZF
eval "$(fzf --zsh)"

# Tmuxifier
eval "$(tmuxifier init -)"

# Zoxide
eval "$(zoxide init zsh)"

function flutter-clean() {
  flutter clean
  rm -rf ios/Pods
  rm -rf ios/.symlinks
  rm -rf ios/Flutter/Flutter.framework
  rm -rf ios/Flutter/Flutter.podspec
  flutter pub get
  cd ios && pod install && cd ..
  dart run build_runner build --delete-conflicting-outputs
  flutter gen-l10n
  flutter analyze
}

# Flutter development
function flutter-watch(){
  tmux split-window -h -p 50 \;\
  send-keys 'ulimit -n 65536 && npx -y nodemon --legacy-watch -e dart -x "[ -f /tmp/tf1.pid ] && cat /tmp/tf1.pid | xargs kill -s USR1 || true"' Enter \;\
  select-pane -t 1 \;\
  send-keys "flutter run $1 $2 $3 $4 --pid-file=/tmp/tf1.pid" Enter \;
}

# Android utilities
function adb-screenshot() {
 adb exec-out screencap -p > /tmp/screenshot.png && open /tmp/screenshot.png
}

# Android emulator helpers
function _closeEmulators() {
    echo "Checking for running emulators..."
    if adb devices | grep -q emulator; then
        echo "Closing running emulator..."
        adb -e emu kill
        sleep 3
    fi
}

function list_emulators() {
    echo "Available Android Emulators:"
    emulator -list-avds
}

function andemu() {
    _closeEmulators
    
    echo "\nAvailable emulators:"
    emulator -list-avds | nl -v 0
    
    typeset num_avds=$(emulator -list-avds | wc -l)
    
    echo "\nEnter the number (0-$((num_avds-1))) of the emulator to start:"
    read selection
    
    if [[ ! $selection =~ ^[0-9]+$ ]] || [ $selection -ge $num_avds ]; then
        echo "Invalid selection. Please enter a number between 0 and $((num_avds-1))"
        return 1
    fi
    
    typeset selected_avd=$(emulator -list-avds | sed -n "$((selection+1))p")
    echo "Starting $selected_avd..."
    emulator -avd $selected_avd &
}

function wipeemu() {
    _closeEmulators
    
    echo "\nAvailable emulators:"
    emulator -list-avds | nl -v 0
    
    typeset num_avds=$(emulator -list-avds | wc -l)
    
    echo "\nEnter the number (0-$((num_avds-1))) of the emulator to wipe:"
    read selection
    
    if [[ ! $selection =~ ^[0-9]+$ ]] || [ $selection -ge $num_avds ]; then
        echo "Invalid selection. Please enter a number between 0 and $((num_avds-1))"
        return 1
    fi
    
    typeset selected_avd=$(emulator -list-avds | sed -n "$((selection+1))p")
    
    echo "\nAre you sure you want to wipe data from '$selected_avd'? [y/N]"
    read confirm
    
    if [[ $confirm =~ ^[Yy]$ ]]; then
        echo "Wiping data from $selected_avd..."
        emulator -avd $selected_avd -wipe-data
        echo "Emulator started with fresh data!"
    else
        echo "Operation cancelled."
    fi
}

function andrun() {
    _closeEmulators
    
    echo "\nAvailable emulators:"
    emulator -list-avds | nl -v 0
    
    typeset num_avds=$(emulator -list-avds | wc -l)
    
    echo "\nEnter the number (0-$((num_avds-1))) of the emulator to run:"
    read selection
    
    if [[ ! $selection =~ ^[0-9]+$ ]] || [ $selection -ge $num_avds ]; then
        echo "Invalid selection. Please enter a number between 0 and $((num_avds-1))"
        return 1
    fi
    
    typeset selected_avd=$(emulator -list-avds | sed -n "$((selection+1))p")
    
    echo "\nDo you want to perform a clean build? [y/N]"
    read clean_build
    
    if [[ $clean_build =~ ^[Yy]$ ]]; then
        echo "Performing clean build..."
        ./gradlew clean build assembleDebug -x lint
    else
        echo "Building..."
        ./gradlew assembleDebug -x lint
    fi
    
    if [ $? -eq 0 ]; then
        echo "\nBuild successful! Starting emulator..."
        emulator -avd $selected_avd &
        
        echo "Waiting for emulator to boot..."
        adb wait-for-device
        
        until adb shell getprop sys.boot_completed 2>/dev/null | grep -m 1 "1"; do
            sleep 2
        done
        
        echo "Installing app..."
        ./gradlew installDebug
        
        echo "\nApp installed successfully!"
    else
        echo "\nBuild failed! Please check the errors above."
    fi
}

function andrunfast() {
    if [ -z "$1" ]; then
        echo "Usage: andrunfast <emulator-name> [clean]"
        echo "\nAvailable emulators:"
        emulator -list-avds
        return 1
    fi
    
    _closeEmulators
    
    if [ "$2" = "clean" ]; then
        ./gradlew clean build assembleDebug
    else
        ./gradlew assembleDebug
    fi
    
    if [ $? -eq 0 ]; then
        emulator -avd $1 &
        adb wait-for-device
        until adb shell getprop sys.boot_completed 2>/dev/null | grep -m 1 "1"; do
            sleep 2
        done
        ./gradlew installDebug
    fi
}

# Navigation
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias ~="cd ~"
alias cd..="cd .."
alias c="clear"
alias cpwd='pwd | tr -d "\n" | pbcopy && pwd'

# File operations
alias ll="lsd -lah"
alias la="lsd -A"
alias lf="lsd -F"
alias mkdirp="mkdir -p"
alias md="mkdir"
alias del="rm -rf"
alias cpv="cp -iv"
alias mvv="mv -iv"
alias dux="du -h -d 1"
alias tree="tree -C"

# Development tools
alias yz="yazi"
alias f="fzf"
alias n="nvim"
alias sz="source ~/.zshrc"
alias nz="n ~/.zshrc"
alias cc="cd ~/.config"
alias nc="n ~/.config"
alias dev="cd ~/Desktop/dev && tmxdev"

# PDF
if (( $+commands[zathura] )); then
  zathura_plugin_dir="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/zathura/lib/zathura"
  poppler_plugin="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/zathura-pdf-poppler/libpdf-poppler.dylib"
  if [[ -f "$poppler_plugin" && ! -e "$zathura_plugin_dir/libpdf-poppler.dylib" ]]; then
    mkdir -p "$zathura_plugin_dir" && ln -sf "$poppler_plugin" "$zathura_plugin_dir/libpdf-poppler.dylib"
  fi
  unset zathura_plugin_dir poppler_plugin
  alias pdf="zathura --fork"
fi

# Dotnet
alias dwr="dotnet watch run"
alias dnb="dotnet build"
alias dnc="dotnet clean"
alias dnr="dotnet restore"
alias dnt='dotnet test --logger "console;verbosity=detailed"'
alias dotnetFull='dnc && dnr && dnb && dnt'
dotnet9() { DOTNET_ROOT="$HOME/.dotnet" "$HOME/.dotnet/dotnet" "$@"; }

# Tmux
alias tmx="tmux"
alias tmxdev="tmux new-session -s dev -n dev -d && tmux send-keys -t dev 'cd ~/Desktop/dev' C-m && tmux attach-session -t dev"

# Go
alias gob="go build"
alias gor="go run"
alias goc="go clean"
alias gof="go fmt"

# Package management
alias showPackage="bat package.json"

# Neovim maintenance
alias cleanUpNeovim="rm -rf ~/.local/share/nvim && rm -rf ~/.local/state/nvim && rm -rf ~/.cache/nvim"

# Android development
alias andbuild='./gradlew clean build assembleDebug --configuration-cache --no-daemon'
alias andclean='./gradlew clean'
alias andinstall='./gradlew installDebug'
alias andlist='emulator -list-avds'
alias andkill='_closeEmulators'
alias anddevices='adb devices'
alias andrestart='adb kill-server && adb start-server'
alias andclearapp='adb shell pm clear'

# Android debugging
alias andwarnings='./gradlew assembleDebug --warning-mode all'
alias andinfo='./gradlew assembleDebug --info'
alias anddebug='./gradlew assembleDebug --debug'
alias andstacktrace='./gradlew assembleDebug --stacktrace'
alias andscan='./gradlew assembleDebug --scan'
alias andlint='./gradlew lintDebug && open app/build/reports/lint-results-debug.html'

# Git
alias gs="git status -sb"
alias ga="git add ."
alias gc="git commit -m"
alias gp="git push"
alias gpl="git pull"
alias gl="git log --oneline --graph --decorate"
alias gco="git checkout"
alias gcb="git checkout -b"
alias grm="git rm"
alias gstash="git stash"

# System monitoring
alias mem="top -l 1 -s 0 | grep PhysMem"
alias cpu="top -o cpu"
alias df="df -h"
alias psaux="ps aux -m"
alias reboot="sudo reboot"
alias shutdown="sudo shutdown now"

# Base curl helpers
alias curlj='curl -sS -H "Accept: application/json"'
alias curlv='curl -sv -H "Accept: application/json"'
alias curlcode='curl -sS -o /dev/null -w "%{http_code}\n"'
# JSON body helper (usage: curljson GET url | curljson POST url '{"a":1}')
curljson() {
  local method="${1:-GET}"
  shift
  curl -sS -X "$method" \
    -H "Accept: application/json" \
    -H "Content-Type: application/json" \
    "$@"
}
# Verb shortcuts (pipe to jq when response is JSON)
alias curlget='curljson GET'
alias curlpost='curljson POST'
alias curlput='curljson PUT'
alias curlpatch='curljson PATCH'
alias curldelete='curljson DELETE'
# Pretty-print JSON responses
alias curljq='curlj'
alias jqpretty='jq .'
# Optional: always pretty-print if jq exists
curljqp() {
  curlj "$@" | jq .
}

# Network
alias pingg="ping google.com"
alias myip="curl ifconfig.me"
alias ports="lsof -i -P -n | grep LISTEN"
alias flushdns="sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder"

# Homebrew
alias brewup="brew update && brew upgrade && brew cleanup"
alias brews="brew services list"
alias brewsearch="brew search"
alias brewinfo="brew info"

# NPM
alias npmi="npm install"
alias npms="npm start"
alias npmb="npm run build"
alias npmt="npm test"
alias npmu="npm update"
alias mcp="npx @michaellatman/mcp-get"

# Python
alias py="python3"

# pnpm
export PNPM_HOME="/Users/rubentanahara/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH" ;;
esac
# pnpm end
#

# bun completions
[ -s "/Users/rubentanahara/.bun/_bun" ] && source "/Users/rubentanahara/.bun/_bun"

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /Users/rubentanahara/.dart-cli-completion/zsh-config.zsh ]] && . /Users/rubentanahara/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]


## claude code
alias ch='claude --model haiku --dangerously-skip-permissions'
alias cs='claude --model "sonnet[1m]" --dangerously-skip-permissions'
alias cop='claude --model opusplan --dangerously-skip-permissions'
alias co5='claude --model "opus[1m]" --dangerously-skip-permissions'
alias cf5='claude --model fable'
alias cplt='copilot'
cc-product() {
  local model="claude-opus-5-5[1m]"
  if [[ ($1 == -m || $1 == --model) && -n $2 ]]; then
    model=$2
    shift 2
  fi
  claude --model "$model" --agent product-engineer --dangerously-skip-permissions "$@"
}
cc-ga() {
  local model="claude-opus-5-5[1m]"
  if [[ ($1 == -m || $1 == --model) && -n $2 ]]; then
    model=$2
    shift 2
  fi
  claude --model "$model" --agent grand-architect --dangerously-skip-permissions "$@"
}
codex() {
  local kickoff
  kickoff="$(git rev-parse --show-toplevel 2> /dev/null)/.github/hooks/session-kickoff.json"
  if (( $# == 0 )) && [[ -f $kickoff ]]; then
    command codex "$(jq -r '.hooks.sessionStart[0].prompt' "$kickoff")"
  else
    command codex "$@"
  fi
}
alias qn='bash ~/.claude/skills/quick-note.sh'

## .NET SDK (Homebrew formula: brew install dotnet)
# Points DOTNET_ROOT at the Homebrew keg so tools/IDEs resolve SDK 10.0.301.
export DOTNET_ROOT="/opt/homebrew/opt/dotnet@10/libexec"
export PATH="$DOTNET_ROOT:$PATH"
eval "$(direnv hook zsh)"

export ANTHROPIC_BASE_URL=http://127.0.0.1:8787

function awsinv() {
  local region="${1:-us-east-2}"
  aws lightsail get-container-services --region "$region" --query 'containerServices[].[`"lightsail-container"`,containerServiceName,state]' --output text
  aws lightsail get-relational-databases --region "$region" --query 'relationalDatabases[].[`"lightsail-database"`,name,state]' --output text
  aws rds describe-db-instances --region "$region" --query 'DBInstances[].[`"rds-instance"`,DBInstanceIdentifier,DBInstanceStatus]' --output text
  aws cognito-idp list-user-pools --max-results 20 --region "$region" --query 'UserPools[].[`"cognito-user-pool"`,Name,Id]' --output text
  aws s3api list-buckets --query 'Buckets[].[`"s3-bucket"`,Name,CreationDate]' --output text
  aws ec2 describe-instances --region "$region" --query 'Reservations[].Instances[].[`"ec2-instance"`,InstanceId,State.Name]' --output text
}

[ -f "$HOME/.config/zshrc/.zshrc.local" ] && source "$HOME/.config/zshrc/.zshrc.local"

export PATH="$HOME/.local/bin:$PATH"

[ -f "$HOME/.config/zsh/harness.zsh" ] && source "$HOME/.config/zsh/harness.zsh"

[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"

(( $+commands[atuin] )) && eval "$(atuin init zsh)"

autoload -Uz bashcompinit && bashcompinit
autoload -Uz compinit && compinit
complete -C '/opt/homebrew/bin/aws_completer' aws

# >>> headroom persistent env >>>
export HEADROOM_PORT=8787
export HEADROOM_HOST=127.0.0.1
export HEADROOM_MODE=cache
export HEADROOM_BACKEND=anthropic
export HEADROOM_EMBEDDER_RUNTIME=cpu
export HEADROOM_KOMPRESS_BACKEND=onnx
export ANTHROPIC_BASE_URL=http://127.0.0.1:8787
export ENABLE_TOOL_SEARCH=true
# <<< headroom persistent env <<<
