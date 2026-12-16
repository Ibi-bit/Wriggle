#!/usr/bin/env bash
# Wriggle installer: asks a few questions and creates a new game project.
#   curl -fsSL https://raw.githubusercontent.com/Ibi-bit/Wriggle/master/install.sh | bash
#
# For testing: WRIGGLE_SOURCE=/path/to/checkout uses local files instead of downloading,
# and WRIGGLE_TTY=/path/to/answers reads the answers from a file.

main() {
    set -euo pipefail

    local repo="Ibi-bit/Wriggle" branch="master"
    local tty="${WRIGGLE_TTY:-/dev/tty}"
    if ! { exec 3<"$tty"; } 2>/dev/null; then
        die "I need a terminal to ask you questions. Run this from a normal terminal window."
    fi

    printf '\n  \033[1mWriggle\033[0m - a 2D game engine for C# and raylib\n\n'

    command -v git  >/dev/null || die "git isn't installed. Get it from https://git-scm.com/downloads then run this again."
    command -v curl >/dev/null || die "curl isn't installed. Install it, then run this again."
    command -v tar  >/dev/null || die "tar isn't installed. Install it, then run this again."
    dotnet_cmd=dotnet
    ensure_dotnet

    local name dir title width height
    while true; do
        ask name "Project name" "MyGame"
        if [[ ! $name =~ ^[A-Za-z][A-Za-z0-9_]*$ ]]; then
            echo "  Use letters, numbers and _ only, starting with a letter (e.g. SpaceWorms)."
        elif [[ " gameconfig debugui gamescene scenemanager color random path file vector2 controller inputbinding imgui math game scene scenes core ui program system raylib raylib_cs wriggle imguinet rlimgui_cs content modules abstract as base bool break byte case catch char checked class const continue decimal default delegate do double else enum event explicit extern false finally fixed float for foreach goto if implicit in int interface internal is lock long namespace new null object operator out override params private protected public readonly ref return sbyte sealed short sizeof stackalloc static string struct switch this throw true try typeof uint ulong unchecked unsafe ushort using virtual void volatile while " == *" $(lower "$name") "* ]]; then
            echo "  '$name' clashes with a name used by C# or the engine. Try another."
        else
            break
        fi
    done

    while true; do
        ask dir "Folder to create it in" "$PWD/$name"
        [[ $dir == "~" || $dir == "~/"* ]] && dir="$HOME${dir:1}"
        command -v cygpath >/dev/null && dir=$(cygpath -u "$dir")
        [[ $dir == /* ]] || dir="$PWD/$dir"
        if [[ -e $dir ]] && { [[ ! -d $dir ]] || [[ -n $(ls -A "$dir") ]]; }; then
            echo "  $dir already exists and isn't empty. Pick another."
        else
            break
        fi
    done

    ask title "Window title" "$name"
    ask_number width  "Window width"  1280
    ask_number height "Window height" 720

    echo
    echo "  Optional modules (Core is always included):"
    local modules=(Core)
    confirm "Add VisualEffects (sprite animation, explosions)?" n && modules+=(VisualEffects)
    confirm "Add Physics (bodies, destructible terrain)?" n && modules+=(Physics)
    if confirm "Add Sound (2D sound propagation; only tested on Linux so far)?" n; then
        modules+=(Sound)
        confirm "Add Footsteps (footstep sounds by floor material)?" n && modules+=(Footsteps)
    fi

    echo
    local run_now=n
    confirm "Run the game when it's ready?" y && run_now=y

    echo
    step "Getting Wriggle"
    mkdir -p "$dir"
    if [[ -n ${WRIGGLE_SOURCE:-} ]]; then
        (cd "$WRIGGLE_SOURCE" && tar --exclude=.git --exclude=./Modules --exclude=./bin --exclude=./obj -cf - .) | tar -xf - -C "$dir"
    else
        curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$branch" | tar -xzf - -C "$dir" --strip-components=1
    fi
    cd "$dir"
    rm -rf install.sh install.ps1 .gitmodules Modules README.md

    step "Setting up $name"
    local file content
    for file in Program.cs Core/*.cs Scenes/*.cs UI/*.cs My2DGame.csproj; do
        content=$(<"$file")
        printf '%s\n' "${content//My2DGame/$name}" > "$file"
    done
    mv My2DGame.csproj "$name.csproj"

    local escaped=${title//\\/\\\\}
    escaped=${escaped//\"/\\\"}
    replace Core/GameConfig.cs '"New Game"' "\"$escaped\""
    replace Core/GameConfig.cs 'WindowWidth { get; set; } = 1280' "WindowWidth { get; set; } = $width"
    replace Core/GameConfig.cs 'WindowHeight { get; set; } = 720' "WindowHeight { get; set; } = $height"

    # Switch the chosen modules on. These go before the other properties,
    # because Physics has to be on before AllowUnsafeBlocks is evaluated.
    local m props=""
    for m in "${modules[@]}"; do
        [[ $m == Core ]] || props+="    <UseWriggle$m>true</UseWriggle$m>"$'\n'
    done
    [[ -z $props ]] || replace "$name.csproj" "    <OutputType>" "$props    <OutputType>"

    cat > README.md <<README
# $name

Made with [Wriggle](https://github.com/$repo).

\`\`\`bash
dotnet run
\`\`\`

Start in \`Scenes/GameScene.cs\`: it explains what goes where. Put images, sounds and fonts in \`Content/\`.

F1 shows the ImGui demo, F2 toggles the debug window, F10 takes a screenshot.

If you clone this project on another computer, use \`git clone --recurse-submodules\` so the engine modules come with it.
README

    step "Downloading modules: ${modules[*]}"
    git init -q
    for m in "${modules[@]}"; do
        git submodule add -q "https://github.com/Ibi-bit/Wriggle.$m.git" "Modules/Wriggle.$m"
    done
    git add -A
    git commit -qm "Create $name with Wriggle" 2>/dev/null \
        || echo "  (Skipped the first git commit: set your git name and email, then commit when you like.)"

    step "Building (the first time takes a minute)"
    dotnet build --nologo -v quiet || die "The project was created in $dir but didn't build. The error is above."

    printf '\n  \033[1;32mDone!\033[0m %s is in %s\n\n' "$name" "$dir"
    printf '    cd %q\n    %s run\n\n  Then open Scenes/GameScene.cs and start changing things.\n\n' "$dir" "$dotnet_cmd"

    if [[ $run_now == y ]]; then
        dotnet run --no-build
    fi
}

die()   { printf '\n  \033[31m%s\033[0m\n\n' "$1" >&2; exit 1; }
step()  { printf '  \033[36m==>\033[0m %s\n' "$1"; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# ask VARIABLE "Question" "default"
ask() {
    local reply=""
    printf '  %s [%s]: ' "$2" "$3"
    IFS= read -r reply <&3 || die "Cancelled."
    printf -v "$1" '%s' "${reply:-$3}"
}

ask_number() {
    while true; do
        ask "$1" "$2" "$3"
        [[ ${!1} =~ ^[1-9][0-9]{1,4}$ ]] && return
        echo "  That needs to be a whole number, like $3."
    done
}

# confirm "Question" y|n
confirm() {
    local reply="" hint="y/N"
    [[ $2 == y ]] && hint="Y/n"
    printf '  %s [%s]: ' "$1" "$hint"
    IFS= read -r reply <&3 || die "Cancelled."
    [[ ${reply:-$2} == [Yy]* ]]
}

# replace FILE "literal text" "replacement"
replace() {
    local content
    content=$(<"$1")
    [[ $content == *"$2"* ]] || die "Couldn't find '$2' in $1. Please report this."
    # Split and rejoin: ${var/a/b} treats quotes and & differently across bash versions.
    printf '%s%s%s\n' "${content%%"$2"*}" "$3" "${content#*"$2"}" > "$1"
}

ensure_dotnet() {
    export PATH="$PATH:$HOME/.dotnet"
    if command -v dotnet >/dev/null && dotnet --list-sdks 2>/dev/null | grep -qE '^([89]|[1-9][0-9])\.'; then
        return
    fi
    echo "  Wriggle needs the .NET SDK (8 or newer), and you don't have it."
    confirm "Install it now into ~/.dotnet? (no admin rights needed)" y \
        || die "No problem. Install it from https://dotnet.microsoft.com/download then run this again."
    step "Installing .NET"
    dotnet_cmd="$HOME/.dotnet/dotnet"
    local script
    script=$(mktemp)
    curl -fsSL https://dot.net/v1/dotnet-install.sh -o "$script"
    bash "$script" --channel LTS --install-dir "$HOME/.dotnet"
    rm -f "$script"
    export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$PATH"
    command -v dotnet >/dev/null || die ".NET didn't install properly. Get it from https://dotnet.microsoft.com/download"
    echo "  To use 'dotnet' in new terminals, add $HOME/.dotnet to your PATH."
    echo
}

# Wrapped in a function so a half-downloaded script can't run half an install.
main "$@"
