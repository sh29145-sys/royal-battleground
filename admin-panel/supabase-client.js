// Live Supabase REST Client for Royal Battleground Admin Panel
window.SupabaseClient = {
  URL: "https://eavxpbshjdnjalufsdjc.supabase.co",
  KEY: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVhdnhwYnNoamRuamFsdWZzZGpjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc5Mjg2MTksImV4cCI6MjExMzUwNDYxOX0.NBkOXWYG5fGfOPAXZZsite-DKoXY6fldwh88QRG6gcQ",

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
