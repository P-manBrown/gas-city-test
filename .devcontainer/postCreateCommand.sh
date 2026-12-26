#!/usr/bin/env bash
set -eu

echo 'Setting up GitHub CLI...'
# ~/.config/gh is a named volume; Docker creates its mount point owned by root.
sudo chown -R "$(whoami)" "${HOME}/.config/gh"
# Let git use the gh login for GitHub (what gh auth setup-git writes, without
# requiring a login first), so a new clone works without extra setup.
for host in github.com gist.github.com; do
	git config --global "credential.https://${host}.helper" ''
	git config --global --add "credential.https://${host}.helper" '!gh auth git-credential'
done
if ! gh auth status > /dev/null 2>&1; then
	echo 'GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".'
fi

echo 'Setting up git-spice...'
# git-spice keeps its state in each clone's .git, so every new clone needs it.
# Re-running init keeps tracked branches (only --reset drops them).
git-spice --no-prompt repo init --trunk main --remote origin
# Let the merge commands of git-spice merge a stack by squash, and stop it
# from commenting stack navigation on pull requests.
git config --local spice.experiment.merge true
git config --local spice.merge.method squash
git config --local spice.submit.navigationComment false
