import React, { useState } from "react";
import "maplibre-gl/dist/maplibre-gl.css";

export default function App() {
  const [lang, setLang] = useState<"en" | "ja" | "my">("en");
  const [query, setQuery] = useState("駅");
  const [reply, setReply] = useState("");
  const aiUrl = import.meta.env.VITE_AI_BASE_URL || "http://localhost:8000";

  const askAi = async () => {
    setReply("...");
    try {
      const res = await fetch(`${aiUrl}/api/ai/assistant`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: query, mode: "dictionary", ui_language: lang }),
      });
      const data = await res.json();
      setReply(data.reply || JSON.stringify(data));
    } catch (e) {
      setReply("AI service unreachable. Make sure FastAPI & Ollama are running.");
    }
  };

  return (
    <main style={{ fontFamily: "system-ui, sans-serif", maxWidth: 760, margin: "2rem auto", padding: "0 1rem" }}>
      <h1>NihonMate (日本メイト)</h1>
      <p>Your Japanese Language &amp; Everyday Life Companion</p>
      <div style={{ marginBottom: "1rem" }}>
        <button onClick={() => setLang("en")}>English</button>{" "}
        <button onClick={() => setLang("ja")}>日本語</button>{" "}
        <button onClick={() => setLang("my")}>မြန်မာ</button>
      </div>
      <div style={{ display: "flex", gap: 8 }}>
        <input value={query} onChange={(e) => setQuery(e.target.value)} style={{ flex: 1, padding: 8 }} />
        <button onClick={askAi} style={{ padding: "8px 16px" }}>Ask NihonMate</button>
      </div>
      {reply && <pre style={{ background: "#f5f5f4", padding: 12, marginTop: 16, whiteSpace: "pre-wrap" }}>{reply}</pre>}
    </main>
  );
}
