#!/bin/bash

# --- Configuration ---
DOTFILES_DIR="$HOME/dotfiles"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d%H%M%S)"

# Define your config dir (Use standard env var, or fallback to default)
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

# List of files/folders to symlink
# Format: ["source_path_in_repo"]="absolute_destination_path"
# NOTE: Use double quotes "" for the value so the variables expand!
declare -A FILES_TO_SYMLINK=(
    # --- Home Directory Files ---
    [".bashrc"]="$HOME/.bashrc"
    [".vimrc"]="$HOME/.vimrc"
    [".gitconfig"]="$HOME/.gitconfig"
		["tmux"]="$CONFIG_DIR/tmux"

    # --- Config Directory Files (using the variable) ---
    ["nvim"]="$CONFIG_DIR/nvim"
    
    # You can also link whole folders
    # ["alacritty"]="$CONFIG_DIR/alacritty"
)

# --- The Script ---

mkdir -p "$BACKUP_DIR"

echo "Starting dotfile sync..."
echo "Configuration directory set to: $CONFIG_DIR"

for file in "${!FILES_TO_SYMLINK[@]}"; do
    src="$DOTFILES_DIR/$file"
    dest="${FILES_TO_SYMLINK[$file]}"

    # 1. Check if source exists
    if [ ! -e "$src" ]; then
        echo "⚠️  WARNING: Source file '$src' does not exist. Skipping."
        continue
    fi

    # 2. Create destination folder if missing
    dest_dir=$(dirname "$dest")
    if [ ! -d "$dest_dir" ]; then
        echo "📁 Creating missing directory: $dest_dir"
        mkdir -p "$dest_dir"
    fi

    # 3. Handle existing files
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        current_link=$(readlink "$dest")

        # Skip if already linked correctly
        if [ "$current_link" == "$src" ]; then
            echo "✅ $dest is already correctly linked."
            continue
        fi

        # Backup existing file/folder
        echo "📦 Backing up existing $dest to $BACKUP_DIR"
        mv "$dest" "$BACKUP_DIR/"
    fi

    # 4. Create the symlink
    echo "🔗 Linking $src -> $dest"
    ln -s "$src" "$dest"
done

echo "Dotfile setup complete!"

# Cleanup backup folder if empty
if [ "$(ls -A "$BACKUP_DIR")" ]; then
    echo "   Backups stored in: $BACKUP_DIR"
else
    rm -d "$BACKUP_DIR"
fi
