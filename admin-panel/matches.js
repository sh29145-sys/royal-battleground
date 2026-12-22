// Live Match Monitor: Match 1, Match 2, Match 3 with Real Players vs Bots
window.MatchesModule = {
  matches: [
    { id: "Match #1", mode: "Battle Royale (20m)", realTotal: 20, realAlive: 14, botsTotal: 80, botsAlive: 38, timeLeft: "08:42", status: "LIVE" },
    { id: "Match #2", mode: "Battle Royale (20m)", realTotal: 15, realAlive: 15, botsTotal: 85, botsAlive: 81, timeLeft: "17:15", status: "LIVE" },
    { id: "Match #3", mode: "Clash Squad (4v4)", realTotal: 8, realAlive: 8, botsTotal: 0, botsAlive: 0, timeLeft: "Round 4/7", status: "LIVE" }
  ],

  render(container) {
    const totalReal = this.matches.reduce((s, m) => s + m.realAlive, 0);
    const totalBots = this.matches.reduce((s, m) => s + m.botsAlive, 0);

    container.innerHTML = `
      <div class="stat-grid">
        <div class="stat-box"><div class="muted">Active Matches</div><div class="stat-val">${this.matches.length}</div></div>
        <div class="stat-box"><div class="muted">Real Players Online</div><div class="stat-val">${totalReal}</div></div>
        <div class="stat-box"><div class="muted">AI Bots Running</div><div class="stat-val">${totalBots}</div></div>
      </div>
      <table>
        <thead><tr><th>Match</th><th>Mode</th><th>Real Players</th><th>AI Bots</th><th>Time Left</th><th>Action</th></tr></thead>
        <tbody>
          ${this.matches.map((m, idx) => `
            <tr>
              <td><strong>${m.id}</strong></td>
              <td>${m.mode}</td>
              <td>${m.realAlive} / ${m.realTotal}</td>
              <td>${m.botsAlive} / ${m.botsTotal}</td>
              <td>${m.timeLeft}</td>
              <td><button class="btn-danger" data-end="${idx}">Force End</button></td>
            </tr>
          `).join("")}
        </tbody>
      </table>
    `;

    container.querySelectorAll("button[data-end]").forEach(btn => {
      btn.addEventListener("click", (e) => {
        this.matches.splice(Number(e.target.dataset.end), 1);
        this.render(container);
      });
    });
  }
};
