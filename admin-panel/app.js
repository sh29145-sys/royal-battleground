// Main Admin Panel Controller
const ADMIN_PIN = "1234";

document.getElementById("loginBtn").addEventListener("click", () => {
  const pin = document.getElementById("adminPin").value;
  if (pin === ADMIN_PIN) {
    document.getElementById("loginGate").classList.add("hidden");
    document.getElementById("dashboard").classList.remove("hidden");
    renderAll();
  } else {
    document.getElementById("loginErr").textContent = "गलत PIN! (Default: 1234)";
  }
});

document.getElementById("logoutBtn").addEventListener("click", () => {
  document.getElementById("dashboard").classList.add("hidden");
  document.getElementById("loginGate").classList.remove("hidden");
  document.getElementById("adminPin").value = "";
});

document.querySelectorAll(".tab-btn").forEach(btn => {
  btn.addEventListener("click", () => {
    document.querySelectorAll(".tab-btn").forEach(b => b.classList.remove("active"));
    document.querySelectorAll(".tab-panel").forEach(p => p.classList.remove("active"));
    btn.classList.add("active");
    document.getElementById(`tab-${btn.dataset.tab}`).classList.add("active");
  });
});

document.getElementById("exportConfigBtn").addEventListener("click", () => {
  const payload = {
    flags: window.FeatureModule.exportJSON(),
    ads: window.AdsModule.state
  };
  navigator.clipboard?.writeText(JSON.stringify(payload, null, 2));
  alert("Remote Config JSON Copied to Clipboard!");
});

function renderAll() {
  window.FeatureModule.render(document.getElementById("tab-features"));
  window.MatchesModule.render(document.getElementById("tab-matches"));
  window.AdsModule.render(document.getElementById("tab-ads"));
  window.SecurityModule.render(document.getElementById("tab-security"));
}
