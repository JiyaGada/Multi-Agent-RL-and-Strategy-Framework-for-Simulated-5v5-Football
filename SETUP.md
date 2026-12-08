# Setup Guide: Simulated 5v5 Football (Py2D + RoboCup 2D)

This guide gets you from a fresh machine to watching a 5v5 match between the Py2D base team and a strong baseline team (CYRUS). Follow every step in order.

You can use either:

- **Option A: Windows with WSL2** (Ubuntu inside Windows)
- **Option B: Native Linux** (Ubuntu, for example a dual-boot laptop)

Steps are the same for both except where marked **[WSL]** or **[Linux]**.

## What you are installing

| Piece | What it does | Where it comes from |
|---|---|---|
| `rcssserver` | The soccer simulator (the "game") | `scripts/download-rcssserver.sh` (already in this repo) |
| Proxy | Reads game state and passes it to your Python code | `scripts/download-proxy.sh` (already in this repo) |
| Py2D (this repo) | Your team's Python code and decision making | This repo |
| `rcssmonitor` | Window to watch the match | GitHub releases (Step 6) |
| CYRUS | Strong baseline opponent team (binary) | RoboCup archive (Step 7) |

Python 3.12 is required. Newer versions (3.13 and 3.14) fail to install the pinned dependencies.

---

## Step 1: Prepare your system

### [WSL] Install WSL2 and Ubuntu

1. Open **PowerShell as Administrator** and run:

   ```powershell
   wsl --install -d Ubuntu
   ```

2. Restart your PC if asked. Open **Ubuntu** from the Start menu and create a username and password.
3. Back in PowerShell, update WSL, then check that Ubuntu uses version 2:

   ```powershell
   wsl --update
   wsl -l -v
   ```

   The `VERSION` column should say `2`.

4. **Always work inside the Linux filesystem** (your home folder `~`), not under `/mnt/c/...`. Disk access to `/mnt/c` is much slower.
5. The match viewer (Step 6) is a window. Windows 11 shows Linux windows automatically (WSLg). On Windows 10, run `wsl --update` and check that a window opens in Step 6.

### [Linux] Nothing to prepare

Use a recent Ubuntu. Open a terminal.

### [Both] Install system packages

```bash
sudo apt-get update
sudo apt-get install -y git curl wget tar
```

---

## Step 2: Configure your shell (once)

This sets three variables that the rest of the guide relies on. The `APPIMAGE_EXTRACT_AND_RUN` setting lets the simulator programs run without FUSE, which often fails under WSL and sometimes on native Linux too.

```bash
cat >> ~/.bashrc <<'EOF'

# --- 5v5 football project ---
export APPIMAGE_EXTRACT_AND_RUN=1
export P2D="$HOME/Multi-Agent-RL-and-Strategy-Framework-for-Simulated-5v5-Football/py2d"
export CYRUS_DIR="$HOME/baselines/CYRUS"
EOF
source ~/.bashrc
```

`P2D` is the `py2d` folder of this repo. It assumes you clone into your home folder (Step 3) without renaming it. If you use a different location, edit that line in `~/.bashrc`.

---

## Step 3: Get the repo

```bash
cd ~
git clone https://github.com/JiyaGada/Multi-Agent-RL-and-Strategy-Framework-for-Simulated-5v5-Football.git
```

Check it worked:

```bash
ls $P2D
```

You should see `README.md`, `requirements.txt`, `start.py`, `run_5v5.sh`, `scripts`, `src` and so on.

---

## Step 4: Python 3.12 environment

We use [`uv`](https://docs.astral.sh/uv/) because it downloads Python 3.12 for you without touching the system Python.

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Close the terminal and open a new one (or run `source ~/.bashrc`). Then:

```bash
cd $P2D
uv venv --seed --python 3.12 venv
source venv/bin/activate
python --version        # must print Python 3.12.x
which pip               # must point inside .../py2d/venv/bin/
pip install -r requirements.txt
chmod +x generate.sh run_5v5.sh
./generate.sh           # generates the gRPC files
```

Every time you open a new terminal to work on the Py2D team, run `cd $P2D && source venv/bin/activate` first.

---

## Step 5: Download the simulator server and proxy

These scripts are already in the repo. They download the programs into `scripts/rcssserver/` and `scripts/proxy/`:

```bash
cd $P2D/scripts
sh download-rcssserver.sh
sh download-proxy.sh
```

Test that the server starts:

```bash
cd $P2D/scripts/rcssserver
./rcssserver
```

You should see `rcssserver-19.0.0` followed by `Hit CTRL-C to exit`. Press **Ctrl+C** to stop it.

---

## Step 6: Download the match viewer (rcssmonitor)

1. Open the releases page in your browser: <https://github.com/rcsoccersim/rcssmonitor/releases>
2. Download the **AppImage** file from the latest release (the file name contains a version number).
3. Copy it to `~/tools/rcssmonitor` and make it runnable:

   **[WSL]** (replace `YOURNAME` with your Windows username):

   ```bash
   mkdir -p ~/tools
   cp /mnt/c/Users/YOURNAME/Downloads/rcssmonitor*.AppImage ~/tools/rcssmonitor
   chmod +x ~/tools/rcssmonitor
   ```

   **[Linux]**:

   ```bash
   mkdir -p ~/tools
   cp ~/Downloads/rcssmonitor*.AppImage ~/tools/rcssmonitor
   chmod +x ~/tools/rcssmonitor
   ```

4. Test it: `~/tools/rcssmonitor`. A window should open. Close it.

---

## Step 7: Download the baseline opponent (CYRUS)

```bash
mkdir -p ~/baselines && cd ~/baselines
wget https://archive.robocup.info/Soccer/Simulation/2D/binaries/RoboCup/2023/Day4/CYRUS_SS2D_RC2023_D4_BIN.tar.gz
tar -xzf CYRUS_SS2D_RC2023_D4_BIN.tar.gz
cd CYRUS
chmod +x start sample_player sample_coach
```

The archive unpacks into a folder called `CYRUS`. Its own `start` script starts one agent at a time and needs arguments, so create a small launcher that starts a whole team:

```bash
cd ~/baselines/CYRUS
cat > run_team.sh <<'EOF'
#!/bin/bash
# usage: ./run_team.sh [NUM_PLAYERS]   (default 5)
N=${1:-5}
cd "$(dirname "$0")"
trap 'kill $(jobs -p) 2>/dev/null' EXIT INT
for i in $(seq 1 "$N"); do ./start localhost "$PWD" "$i" & sleep 0.5; done
wait
EOF
chmod +x run_team.sh
```

More opponent teams (such as Helios) are available at <https://archive.robocup.info/Soccer/Simulation/2D/binaries/RoboCup/>.

---

## Step 8: Run your first 5v5 match

You need **four terminals**. Start them **in this order** and wait for the cue in each step. A full game takes about 10 minutes.

**Terminal 1: server**

```bash
cd $P2D/scripts/rcssserver
./rcssserver
```

Wait for `Hit CTRL-C to exit`. Leave it running.

**Terminal 2: Py2D team (goalie + 4 players + coach)**

```bash
cd $P2D
./run_5v5.sh
```

`run_5v5.sh` is already in the repo. It starts the five agents and the coach, each with its own RPC server on a random port, and takes about 15 seconds. Wait until Terminal 1 lists 5 `CLS` players and a `CLS` coach connecting.

**Terminal 3: CYRUS team (5 players)**

```bash
cd $CYRUS_DIR
./run_team.sh 5
```

Wait until Terminal 1 lists 5 `CYRUS` players. Lots of `lost move?` lines from CYRUS before kick-off are normal.

**Terminal 4: monitor**

```bash
~/tools/rcssmonitor
```

In the monitor window:

1. Press **Ctrl+C** to connect to the server. Both teams should appear on the pitch.
2. Press **Ctrl+K** to kick off.

When the game ends, Terminal 1 prints a `Game Results` block with the score.

### Stop cleanly (always in this order)

1. Terminal 3: **Ctrl+C**
2. Terminal 2: **Ctrl+C**
3. Close the monitor window
4. Terminal 1: **Ctrl+C**
5. Check that nothing is left running:

   ```bash
   ss -lunp | grep -E ':600[0-2]' || echo "ports free"
   ```

If a process is still listed, stop it with `kill <pid>` using the PID shown. A leftover server often appears under the name `AppRun`.

---

## Where to write your strategy

The Py2D README describes the decision flow. Each player agent runs `SamplePlayerAgent.update_actions`, which uses the formation strategy and a `DecisionMaker`. In normal play it delegates to `KickDecisionMaker` when the player can kick the ball and to `MoveDecisionMaker` otherwise. Kick, set-play and penalty behaviours live in the `Bhv...` classes (for example `BhvKickPlanner`). There are `Starter` variants of several classes that are meant as simpler starting points.

Find these classes in the code:

```bash
cd $P2D
grep -rn "class KickDecisionMaker\|class MoveDecisionMaker\|class FormationStrategy\|class BhvKickPlanner" src
```

Stop and restart Terminal 2 (`./run_5v5.sh`) after every code change.

---

## Useful links

- Py2D documentation: <https://clsframework.github.io/docs/basecode/py2d/>
- Cross Language Soccer Framework paper: <https://arxiv.org/pdf/2406.05621>
- Tutorial video (English): <https://www.youtube.com/watch?v=hH-5rkhiQHg>
- RoboCup 2D server documentation: <https://rcsoccersim.readthedocs.io/>
- rcssmonitor releases: <https://github.com/rcsoccersim/rcssmonitor/releases>
- Baseline team binaries: <https://archive.robocup.info/Soccer/Simulation/2D/binaries/RoboCup/>
