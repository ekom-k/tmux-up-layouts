# tmux-up-layouts

Versioned tmux layouts for people who keep rebuilding the same session by hand.
Each layout lives in `layouts/` as a JSON file, and `bin/tmux-up` turns it into
a running tmux session, or prints the commands when you ask it to.

## Quick start

```sh
git clone https://github.com/ekom-k/tmux-up-layouts.git
cd tmux-up-layouts
bin/tmux-up --list
bin/tmux-up --layout dev --session work
```

Add `--dry-run` to inspect the commands before tmux runs them.

## Options

| Flag | Value | Default | What it does |
| --- | --- | --- | --- |
| `-l, --layout` | name | `dev` | Layout file to load from `layouts/` |
| `-s, --session` | name | `work` | Session to create and attach to |
| `-n, --dry-run` | none | off | Print commands instead of running them |
| `--list` | none | none | Print layout names and exit |
| `-h, --help` | none | none | Print usage and exit |

## Environment

| Variable | Default | What it does |
| --- | --- | --- |
| `TMUX_UP_LAYOUT_DIR` | `./layouts` | Directory holding layout files |

Exit codes: `0` on success, `2` for usage errors and unknown layouts.

## Sample run

```console
$ bin/tmux-up --layout review --session pr --dry-run
tmux new-session -d -s pr -n diff git diff --stat
tmux new-window -t pr: -n tests
tmux new-window -t pr: -n notes
tmux attach-session -t pr
```

## Layout files

A layout is a JSON array with one window object per line, which keeps the
loader dependency free:

```json
[
  {"name": "edit", "command": "nvim"},
  {"name": "shell", "command": ""}
]
```

## Tests

```sh
./tests/run-tests.sh
```

## License

MIT. See `LICENSE`.
