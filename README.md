# tmux-layout-kit

Versioned tmux layouts with a small bootstrap command. Layout files live in `layouts/`, and `bin/tmux-up` creates a session from one of them without manual pane setup.

## Quick start

```sh
git clone https://github.com/aushkinkirill/tmux-layout-kit.git
cd tmux-layout-kit
./bin/tmux-up --layout standard --session work
```

The command is idempotent: if the session exists, it exits after printing a hint. Pass `--force` to rebuild it.

## Commands

| Command | Purpose |
| --- | --- |
| `./bin/tmux-up --list` | List layout names |
| `./bin/tmux-up --layout standard` | Create the standard session |
| `./bin/tmux-up --layout export-review --session csv` | Create a named session |
| `./bin/tmux-up --dry-run --layout standard` | Print tmux commands only |
| `./bin/tmux-up --force --layout standard` | Rebuild an existing session |

## Options

| Flag | Default | Description |
| --- | --- | --- |
| `-l, --layout NAME` | `standard` | Layout file from `layouts/` |
| `-s, --session NAME` | layout name | tmux session name |
| `-n, --dry-run` | off | Print commands without running tmux |
| `-f, --force` | off | Kill and rebuild an existing session |
| `-L, --socket NAME` | default socket | Use a separate tmux socket |
| `--list` | | Print available layout names |
| `-h, --help` | | Show usage |
| `-V, --version` | | Show version |

Exit codes: `0` for success, `2` for usage errors or a missing layout.

## Layout format

Each layout is a small YAML file with a `name` and one or more windows:

```yaml
name: standard
description: Two-window workspace for shell work and logs
windows:
  - name: shell
    panes: 2
    layout: even-horizontal
  - name: logs
    panes: 1
    layout: tiled
```

`panes` must be a positive integer. `layout` uses a tmux layout name such as `even-horizontal`, `main-vertical`, or `tiled`.

## Sample run

```console
$ ./bin/tmux-up --dry-run --layout standard --session demo
tmux new-session -d -s demo -n shell
tmux split-window -t demo:shell -h
tmux select-layout -t demo:shell even-horizontal
tmux new-window -t demo -n logs
tmux select-layout -t demo:logs tiled
tmux select-window -t demo:1
```

## Tests

```sh
./tests/run.sh
```

The test script checks shell syntax, layout listing, dry-run output, and missing-layout handling.
