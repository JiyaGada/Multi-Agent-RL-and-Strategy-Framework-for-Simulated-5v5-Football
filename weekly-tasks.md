# Weekly Tasks & Deliverables (py2d)

This document outlines the weekly milestones for our **Autonomous 5v5 Football** mentorship program using `CLSFramework/py2d`. Each mentee will independently design, train, and benchmark their own 5v5 strategy. Because `py2d` runs on `rcssserver` over gRPC, we use a **Hybrid Tactical RL** approach: `py2d`'s built-in low-level skills handle kicking and dashing, while you build custom formations and train RL policies to make high-level tactical decisions.

---

## Week 1: Setup, RL Foundations & Repo Familiarization *(Completed)*

* Set up WSL/Docker, Python virtual environment, and `py2d` (`rcssserver`, proxy, and `rcssmonitor`).
* Complete introductory RL reading (MDPs, Bellman equation, Q-Learning).
* Run a baseline match between two default `py2d` agents and verify everything works end-to-end.

---

## Week 2: Codebase Deep-Dive & Heuristic Baseline

**Focus:** Understand the `py2d` decision pipeline and build a rule-based strategy that beats the default base code.

### Tasks

1. **Configure Team Size & CLI Flags:** Update `start.py` (using `--goalie` and `--player` flags) to standardize matches to 5v5 (1 goalie + 4 outfielders). **Important:** Do *not* hardcode the gRPC port (`50051`) or team name—ensure both remain configurable via CLI flags or a config file so your strategy can easily run head-to-head against other mentees.
2. **Trace the Decision Flow:** Inspect `SamplePlayerAgent.update_actions`, `FormationStrategy.update`, and `PlayOnDecisionMaker` to understand how world state (player/ball positions, velocities, stamina) maps to actions.
3. **Custom Heuristic Strategy:** Improve on the default `py2d` logic—tune formation coordinates in `src/` and add rule-based passing/shooting priorities (e.g., shoot if inside the penalty box with a clear angle; otherwise pass to the most forward unmarked teammate).
4. **Automated Match Logger:** Write a lightweight script to parse server/agent logs and record goals scored, goals conceded, and possession percentage across 5–10 matches.

### Deliverable

* A working heuristic strategy pushed to your branch/fork (with configurable gRPC port and team name).
* A short comparison table (win rate and goal difference) against the unmodified `py2d` base code.

---

## Week 3: MDP Formulation, State Features & Lightweight RL

**Focus:** Formulate football decision-making as an MDP and train your first RL policy on CPU.

### Tasks

1. **State Representation:** Build a feature extractor that converts the `py2d` world model into a compact numerical vector (e.g., ball position, distance/angle to opponent goal, distance to nearest defender, number of open teammates, stamina).
2. **Macro-Action Space:** Define 4–6 discrete high-level actions inside `PlayOnDecisionMaker` (e.g., `0: Shoot`, `1: Pass Forward`, `2: Pass Safe/Back`, `3: Dribble`, `4: Clear/Hold`).
3. **Reward Shaping:** Design dense per-step rewards on top of sparse goal rewards (e.g., `+0.1` for advancing the ball into the opponent's half, `+0.2` for a completed pass, `-0.2` for losing possession, `+5.0` for scoring, `-5.0` for conceding).
4. **First RL Policy (Tabular Q-Learning):** Discretize key state features (e.g., field zone $\times$ defender pressure) and train a Tabular Q-Learning agent in NumPy against the default `py2d` base code.

### Deliverable

* An experience-collection pipeline logging `(state, action, reward, next_state)` transitions.
* A working Tabular Q-Learning policy with a plot of rolling average episode reward over matches.

---

## Week 4: Deep RL Decision Layer (PyTorch DQN / PPO)

**Focus:** Replace the discretized Q-table with a neural network that generalizes across continuous game states.

### Tasks

1. **Headless Fast Training:** Run `rcssserver` without `rcssmonitor` (and enable `synch_mode` if needed) so matches run faster than real-time on CPU.
2. **Implement DQN or PPO in PyTorch:** Build a lightweight 2-layer MLP (64–128 hidden units) so inference stays well within the 100ms server cycle limit.
3. **Training Loop:** Train your policy on collected match transitions (offline replay buffer updated between matches, or online updates during play) against your Week 2 heuristic baseline.
4. **Ablation Study:** Compare at least two reward functions or hyperparameter configurations (e.g., aggressive shooting reward vs. possession-heavy reward).

### Deliverable

* Saved `.pth` model weights and training loss/reward curves.
* Win-rate comparison: Default `py2d` vs. Week 2 Heuristic vs. Week 4 Deep RL.

---

## Week 5: Multi-Agent Strategy, Off-Ball Roles & Self-Play

**Focus:** Scale from a single smart ball-carrier to coordinated 5-player team play.

### Tasks

1. **Role Differentiation:** Use either **parameter sharing** (one shared policy for all outfielders with player role/position as an input feature) or separate **Attacker / Midfielder / Defender** policies.
2. **Off-Ball Behavior:** Pair your on-ball RL policy with smarter off-ball heuristics (marking opponents on defense, making forward runs into open space on attack).
3. **Self-Play & Opponent Pool:** Freeze your Week 4 model as an opponent and train your Week 5 model against it—and against 1–2 other mentees' strategies—to patch exploitable weaknesses.

### Deliverable

* A finalized, self-play-trained strategy verified to run cleanly with custom `--port` and team-name flags so any two mentees' strategies can play head-to-head on a single machine.

---

## Week 6: Head-to-Head Tournament & Final Report

**Focus:** Benchmarking, competition, and documentation.

### Tasks

1. **Round-Robin League:** Pit all 10 mentees' strategies against each other (3–5 matches per pairing) on a single `rcssserver` instance and track points (Win = 3, Draw = 1, Loss = 0) and goal difference.
2. **Replay Highlights:** Record 1–2 notable match replays via `rcssmonitor` showcasing emergent behavior (passing chains, defensive blocks, goals).
3. **Final Report & Cleanup:** Submit a 1–2 page Markdown report covering your state/action design, reward shaping, training curves, key failures, and tournament results.

### Deliverable

* Final tournament leaderboard, match replays, clean submission, and project report.