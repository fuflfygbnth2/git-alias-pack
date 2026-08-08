# git-alias-pack

Curated git aliases plus a force-push guard. The main `.gitconfig` includes an installed fragment at `~/.config/git/aliases.gitconfig`; `install.sh` validates `aliases.toml`, writes the fragment, and drops `git-safe-push` in `~/.local/bin`.

Install:

```
git clone https://github.com/fuflfygbnth2/git-alias-pack && cd git-alias-pack
./install.sh
```

Then add this to `~/.gitconfig`:

```
[include]
	path = ~/.config/git/aliases.gitconfig
```

Use `git pushf` for lease-protected force pushes and `git-safe-push origin <branch>` when you want the guard to check protected branches first.

Run tests with `bash tests/check.sh`.
