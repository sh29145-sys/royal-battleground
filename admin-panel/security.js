// 7-Layer Security Monitor, Ban/Unban & Global Gift Sender
window.SecurityModule = {
  flagged: [
    { id: "RB-998120", name: "HackerTest_01", reason: "Speed Hack Attempt (Server Rejected)", status: "Banned" }
  ],

  render(container) {
    container.innerHTML = `
      <div class="grid">
        <div class="card">
          <h3>🎁 Send Coins / Free Skin to Player</h3>
          <input id="giftId" type="text" placeholder="Player ID (e.g. RB-104829 or ALL)" />
          <input id="giftCoins" type="number" placeholder="Battle Coins (e.g. 500)" />
          <button id="sendGiftBtn" class="btn-primary" style="margin-top:10px;">Send Gift</button>
        </div>
        <div class="card">
          <h3>🔨 Ban Player ID / Device</h3>
          <input id="banId" type="text" placeholder="Player ID to Ban" />
          <input id="banReason" type="text" placeholder="Reason (Aimbot / Mod APK)" />
          <button id="banBtn" class="btn-danger" style="margin-top:10px;">Ban Player</button>
        </div>
      </div>
      <div style="margin-top:18px;">
        <h3>🛡️ Anti-Cheat Flagged Log</h3>
        <table>
          <thead><tr><th>Player ID</th><th>Name</th><th>Reason</th><th>Status</th></tr></thead>
          <tbody>
            ${this.flagged.map(p => `<tr><td>${p.id}</td><td>${p.name}</td><td>${p.reason}</td><td>${p.status}</td></tr>`).join("")}
          </tbody>
        </table>
      </div>
    `;

    container.querySelector("#sendGiftBtn").addEventListener("click", () => {
      const id = container.querySelector("#giftId").value || "ALL";
      const coins = container.querySelector("#giftCoins").value || "500";
      alert(`Sent ${coins} Battle Coins to ${id}!`);
    });

    container.querySelector("#banBtn").addEventListener("click", () => {
      const id = container.querySelector("#banId").value.trim();
      const reason = container.querySelector("#banReason").value.trim() || "Anti-Cheat Violation";
      if (!id) return;
      this.flagged.unshift({ id, name: "User_" + id.slice(-3), reason, status: "Banned" });
      this.render(container);
    });
  }
};
