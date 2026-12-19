# Linux System Information Collector

Take a one-second snapshot of your Linux system and compare it with an earlier run. On Windows, the VS Code tasks run inside **Kali WSL**. The readings describe that Linux environment, not the whole Windows desktop.

## Run in VS Code

1. Open the folder containing `collector.sh` with **File > Open Folder**.
2. Press **Ctrl+Shift+B** to run **Collect snapshot**. Wait for `Saved:` and the report path.
3. Press **Ctrl+Shift+P**, choose **Tasks: Run Task**, then **Show latest report**.
4. Start a program in Kali, collect another snapshot, then run **Compare last two reports**. Lines beginning with `-` belong to the older report and `+` to the newer one.

Use **Tasks: Run Task > Test collector** to check the installation. Tests use temporary reports and leave your saved snapshots alone.

## Where reports go

Each run creates a new file in `~/system-collector/reports/` under your Linux account. For example, `report_2026-12-19_09-00-00_aB12xy.txt`. A random suffix keeps runs from overwriting one another.

The directory has mode `700` and reports have mode `600`. Run as your regular user. Reports can include usernames, IP addresses and connection details. Keep them private, including when sharing your terminal screen. The project does not schedule runs or upload reports.

## Reading a snapshot

| Section | What to look for |
| --- | --- |
| User | The Linux account running the script |
| Operating system | Distribution name from `/etc/os-release` |
| Kernel | Running kernel release |
| Local addresses | Interfaces and assigned addresses |
| CPU sample | In the last row of `vmstat 1 2`, add `us` and `sy` for user and kernel CPU time. The first row averages activity since boot. |
| Memory | The `available` column estimates how much memory programs can use |
| Root disk | The `Use%` column for the Linux root filesystem |
| Login sessions | Recorded sessions, which can be empty in WSL |
| Established TCP | Current TCP connections, which can also be empty |

For example, if `us` is 8 and `sy` is 4, the sample shows 12% user and kernel CPU time. Compare the available memory and CPU columns across runs. Background work can change both values.

## Terminal commands

From the project folder in **Windows PowerShell** run

```powershell
wsl.exe -d kali-linux --exec /bin/bash collector.sh
wsl.exe -d kali-linux --exec /bin/bash reports.sh latest
```

From the project folder in **Linux or a WSL terminal** run

```bash
bash -n collector.sh
bash collector.sh
bash reports.sh latest
# After collecting a second snapshot
bash reports.sh compare
bash tests/test.sh
```

## Troubleshooting

- **CHECK FAILED** means a command failed. Read the error above the marker. The collector continues through all nine sections, saves the report and returns exit code 1. A successful run returns 0.
- **No saved path** means you should check the terminal error and your Linux home directory permissions.
- **Missing tools** on Kali or Ubuntu may require `iproute2` for `ip` and `ss`, `procps` for `vmstat` and `free`, or `diffutils` for `diff`. The scripts also use Bash, grep and GNU coreutils.
- **Different WSL distribution** — use `wsl.exe -l -v` in PowerShell and replace `kali-linux` in `.vscode/tasks.json` with the installed distribution name. Native Linux tasks use `/bin/bash` directly.
- **Unexpected carriage returns** — set the VS Code line ending to **LF** and save the script.
