// All 16+ Heavy Features + Core Flags with instant ON/OFF switches
window.FeatureModule = {
  flags: {
    offline_mode: { label: "Offline Battle Royale Mode", desc: "बिना इंटरनेट 99 Bots के साथ खेलें", on: true },
    zero_pay_to_win: { label: "100% Zero Pay-to-Win", desc: "पैसे से गन डैमेज नहीं बढ़ेगा", on: true },
    destructible_doors_barrels: { label: "Destructible Doors & Barrels", desc: "दरवाज़े और लाल ड्रम फोड़ना", on: true },
    dynamic_weather_shift: { label: "Dynamic Weather Shift", desc: "धूप → शाम → बारिश/तूफान", on: true },
    auto_kill_clip: { label: "Auto Kill / Headshot Clip", desc: "बेस्ट किल क्लिप ऑटो सेव", on: true },
    desi_quick_chat: { label: "Desi & Funny Quick-Chat", desc: "देसी फनी वॉइस डायलॉग्स", on: true },
    kill_cam_replay: { label: "Slow-Mo Kill-Cam Replay", desc: "मरने पर 5s रीप्ले", on: true },
    reels_status_creator: { label: "9:16 Reels / Status Creator", desc: "WhatsApp/Insta शेयर वीडियो", on: true },
    free_custom_rooms: { label: "Free Unlimited Custom Rooms", desc: "फ्री कस्टम रूम + Pro Rules", on: true },
    grappling_hook: { label: "Grappling Hook", desc: "रस्सी से छत/पहाड़ पर चढ़ना", on: true },
    proximity_all_mic: { label: "Proximity All-Mic", desc: "15m में दुश्मन से लाइव बात", on: true },
    anti_camper_radar: { label: "Anti-Camper Heartbeat Radar", desc: "60s छुपने पर रडार अलर्ट", on: true },
    most_wanted_bounty: { label: "Most Wanted Bounty", desc: "टॉप किलर पर सुपर इनाम", on: true },
    revival_drone: { label: "Revival Drone", desc: "ड्रोन से टीममेट को वापस लाना", on: true },
    thermal_scope_bayonet: { label: "Thermal Scope & Bayonet", desc: "धुएँ के पार देखना + चाकू वार", on: true },
    gulag_second_chance: { label: "1v1 Gulag (Second Chance)", desc: "मरने के बाद 1v1 जीतकर वापसी", on: true },
    tactical_slide: { label: "Tactical Slide", desc: "दौड़ते समय स्लाइड", on: true },
    finisher_move: { label: "Stylish Finisher + Reel", desc: "नॉक दुश्मन पर फिनिशर", on: true },
    weapon_inspect: { label: "Weapon Inspect-to-Fire", desc: "गन घुमाना + तुरंत फायर", on: true },
    winning_dance_reel: { label: "Winning Dance Auto-Reel", desc: "जीत के डांस का 9:16 रील", on: true },
    sunday_royal_cup: { label: "Sunday Royal Cup", desc: "रविवार चैंपियन क्राउन इवेंट", on: false },
    invite_free_skin: { label: "Invite & Get Free Gun Skin", desc: "3 इनवाइट पर फ्री गन स्किन", on: true },
    maintenance_mode: { label: "⚠️ Maintenance Mode", desc: "अपडेट के समय गेम लॉक करें", on: false }
  },

  render(container) {
    const saved = localStorage.getItem("rb_flags");
    if (saved) {
      const parsed = JSON.parse(saved);
      Object.keys(parsed).forEach(k => { if (this.flags[k]) this.flags[k].on = parsed[k]; });
    }
    container.innerHTML = `<div class="grid">${Object.entries(this.flags).map(([key, f]) => `
      <div class="card card-row">
        <div>
          <strong>${f.label}</strong>
          <div class="muted">${f.desc}</div>
        </div>
        <label class="switch">
          <input type="checkbox" data-flag="${key}" ${f.on ? "checked" : ""} />
          <span class="slider"></span>
        </label>
      </div>
    `).join("")}</div>`;

    container.querySelectorAll("input[data-flag]").forEach(el => {
      el.addEventListener("change", (e) => {
        this.flags[e.target.dataset.flag].on = e.target.checked;
        this.save();
      });
    });
  },

  save() {
    const out = {};
    Object.entries(this.flags).forEach(([k, v]) => { out[k] = v.on; });
    localStorage.setItem("rb_flags", JSON.stringify(out));
    if (window.SupabaseClient && window.AdsModule) {
      window.SupabaseClient.saveConfig(out, window.AdsModule.state);
    }
  },

  exportJSON() {
    const out = {};
    Object.entries(this.flags).forEach(([k, v]) => { out[k] = v.on; });
    return out;
  }
};
