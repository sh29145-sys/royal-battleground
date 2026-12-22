// Live Supabase REST Client for Royal Battleground Admin Panel
window.SupabaseClient = {
  URL: "https://eavxpbshjdnjalufsdjc.supabase.co",
  KEY: "sb_publishable_fgZQHlVrVFs6IER0649aqQ_tHHXJMcc",

  async loadConfig() {
    try {
      const res = await fetch(`${this.URL}/rest/v1/game_config?id=eq.1&select=*`, {
        headers: { apikey: this.KEY, Authorization: `Bearer ${this.KEY}` }
      });
      if (!res.ok) return null;
      const rows = await res.json();
      return rows && rows.length ? rows[0] : null;
    } catch {
      return null;
    }
  },

  async saveConfig(flags, ads) {
    try {
      const res = await fetch(`${this.URL}/rest/v1/game_config?id=eq.1`, {
        method: "PATCH",
        headers: {
          apikey: this.KEY,
          Authorization: `Bearer ${this.KEY}`,
          "Content-Type": "application/json",
          Prefer: "return=representation"
        },
        body: JSON.stringify({ flags, ads, updated_at: new Date().toISOString() })
      });
      return res.ok;
    } catch {
      return false;
    }
  }
};
