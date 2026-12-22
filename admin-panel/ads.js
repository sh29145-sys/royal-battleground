// Dynamic Hoarding Ads, Vehicle Ad Slots, and Founder's Billboard Control
window.AdsModule = {
  state: {
    founderEnabled: true,
    founderPhotoUrl: "",
    hoardingEnabled: true,
    hoardingAdUrl: "",
    vehicleAdEnabled: false,
    sher4x4Wrap: "Default Military",
    cobra200Wrap: "Default Red-Black",
    impressions: 14820
  },

  render(container) {
    const saved = localStorage.getItem("rb_ads");
    if (saved) Object.assign(this.state, JSON.parse(saved));

    container.innerHTML = `
      <div class="grid">
        <div class="card">
          <div class="card-row">
            <strong>📸 Founder's Billboard (Saddam)</strong>
            <label class="switch"><input id="founderToggle" type="checkbox" ${this.state.founderEnabled ? "checked" : ""} /><span class="slider"></span></label>
          </div>
          <p class="muted">ON करने पर होर्डिंग पर आपकी फोटो + <em>"Welcome to Royal Battleground — By Saddam"</em> दिखेगा। OFF करने पर यह टेक्स्ट नहीं दिखेगा।</p>
          <input id="founderUrl" type="text" placeholder="Photo URL या Image Path..." value="${this.state.founderPhotoUrl}" />
        </div>

        <div class="card">
          <div class="card-row">
            <strong>📢 Company Hoarding Ad Slot</strong>
            <label class="switch"><input id="hoardingToggle" type="checkbox" ${this.state.hoardingEnabled ? "checked" : ""} /><span class="slider"></span></label>
          </div>
          <p class="muted">Ad न होने पर Default गेम होर्डिंग दिखेगी।</p>
          <input id="hoardingUrl" type="text" placeholder="Company Ad Banner URL..." value="${this.state.hoardingAdUrl}" />
          <p class="muted" style="margin-top:10px;">👁️ Total Ad Impressions: <strong>${this.state.impressions.toLocaleString()}</strong></p>
        </div>

        <div class="card">
          <div class="card-row">
            <strong>🚗 Vehicle Ad Slots (4x4 & Bike)</strong>
            <label class="switch"><input id="vehicleToggle" type="checkbox" ${this.state.vehicleAdEnabled ? "checked" : ""} /><span class="slider"></span></label>
          </div>
          <label class="muted">Sher 4x4 (Off-Road Jeep) Skin</label>
          <input id="sherWrap" type="text" value="${this.state.sher4x4Wrap}" />
          <label class="muted" style="display:block;margin-top:8px;">Cobra 200 (Sports Bike) Skin</label>
          <input id="cobraWrap" type="text" value="${this.state.cobra200Wrap}" />
        </div>
      </div>
      <div style="margin-top:14px;"><button id="saveAdsBtn" class="btn-primary">💾 Save Ad Settings</button></div>
    `;

    container.querySelector("#saveAdsBtn").addEventListener("click", () => {
      this.state.founderEnabled = container.querySelector("#founderToggle").checked;
      this.state.founderPhotoUrl = container.querySelector("#founderUrl").value;
      this.state.hoardingEnabled = container.querySelector("#hoardingToggle").checked;
      this.state.hoardingAdUrl = container.querySelector("#hoardingUrl").value;
      this.state.vehicleAdEnabled = container.querySelector("#vehicleToggle").checked;
      this.state.sher4x4Wrap = container.querySelector("#sherWrap").value;
      this.state.cobra200Wrap = container.querySelector("#cobraWrap").value;
      localStorage.setItem("rb_ads", JSON.stringify(this.state));
      if (window.SupabaseClient && window.FeatureModule) {
        window.SupabaseClient.saveConfig(window.FeatureModule.exportJSON(), this.state);
      }
      alert("Ad Settings Saved (Local + Live Supabase)!");
    });
  }
};
