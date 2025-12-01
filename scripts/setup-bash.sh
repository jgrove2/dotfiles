#!/bin/bash

# Define where your REAL config lives
REAL_BASH_CONFIG="$HOME/dotfiles/.bashrc"

# --- Content for .bashrc ---
# This tells non-login shells (like opening a new tab in Linux) where to look.
BASHRC_CONTENT="
# ~/.bashrc
# This file is a shim. Real config is located in $REAL_BASH_CONFIG

if [ -f \"$REAL_BASH_CONFIG\" ]; then
    source \"$REAL_BASH_CONFIG\"
fi
"

# --- Content for .bash_profile ---
# This tells login shells (like SSH or macOS Terminal) to load .bashrc
BASH_PROFILE_CONTENT="
# ~/.bash_profile
# Load .bashrc if it exists
if [ -f \"\$HOME/.bashrc\" ]; then
    source \"\$HOME/.bashrc\"
fi
"

echo "Configuring Bash shims..."

# 1. Update .bashrc
echo "Updating ~/.bashrc to point to $REAL_BASH_CONFIG..."
# We use > to overwrite. If you want to append safely instead, use >>
echo "$BASHRC_CONTENT" > "$HOME/.bashrc"

# 2. Update .bash_profile
echo "Updating ~/.bash_profile to source ~/.bashrc..."
echo "$BASH_PROFILE_CONTENT" > "$HOME/.bash_profile"

echo "✅ Bash shims updated."
echo "   - ~/.bash_profile now loads ~/.bashrc"
echo "   - ~/.bashrc now loads $REAL_BASH_CONFIG"
echo ""

source "$HOME/.bash_profile"
source "$HOME/.bashrc"
