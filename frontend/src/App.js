
import { useState, useRef, useEffect } from "react";
import "./App.css";

function BotCard({ payload }) {
  if (!payload) return null;
  return (
    <div className="bot-card">
      <div className="bot-result">{payload.result}</div>
      {payload.reason && <div className="bot-reason">السبب: {payload.reason}</div>}

      {payload.steps && payload.steps.length > 0 && (
        <ol className="bot-steps">
          {payload.steps.map((s, i) => (
            <li key={i}>{s.replace(/^\d+\)\s*/, "")}</li> // إزالة الأرقام المكررة
          ))}
        </ol>
      )}

      {payload.links && payload.links.length > 0 && (
        <div className="bot-links">
          {payload.links.map((lnk, i) => (
            <div key={i}>
              <a href={lnk} target="_blank" rel="noreferrer">{lnk}</a>
            </div>
          ))}
        </div>
      )}

     {payload.images && payload.images.length > 0 && (
      <div className="bot-images">
       {payload.images.map((img, i) => (
         <img key={i} src={img} alt={`step-${i}`} />
        ))}
      </div>
      )}

    </div>
  );
}

function App() {
  const [messages, setMessages] = useState([]);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);
  const messagesRef = useRef(null);

  useEffect(() => {
    if (messagesRef.current) messagesRef.current.scrollTop = messagesRef.current.scrollHeight;
  }, [messages]);

  const sendMessage = async () => {
    if (!input.trim()) return;
    const userMsg = { sender: "user", text: input };
    setMessages((m) => [...m, userMsg]);
    setInput("");
    setLoading(true);

    setMessages((m) => [...m, { sender: "bot", typing: true }]);

    try {
      let url = "http://localhost:5000/api/advisor/ask";
      let body = JSON.stringify({ question: input });

      if (input.toLowerCase().includes("الوثائق المنتهية")) {
        url = "http://localhost:5000/api/advisor/info/expired";
        body = null;
      }

      const res = await fetch(url, {
        method: body ? "POST" : "GET",
        headers: { "Content-Type": "application/json" },
        body
      });

      const data = await res.json();

      setMessages((prev) => prev.filter((x) => !(x.sender === "bot" && x.typing)));

      if (!data || (data.error && data.error.length > 0)) {
        setMessages((m) => [...m, { sender: "bot", text: "خطأ: " + (data.error || "غير معروف") }]);
      } else {
        setMessages((m) => [...m, { sender: "bot", payload: data }]);
      }
    } catch (e) {
      setMessages((prev) => prev.filter((x) => !(x.sender === "bot" && x.typing)));
      setMessages((m) => [...m, { sender: "bot", text: "حصل خطأ في الاتصال بالخادم." }]);
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="chat-container">
      <div className="chat-header">مستشار المواطن الحكومي</div>

      <div className="chat-messages" ref={messagesRef}>
        {messages.map((msg, idx) => {
          if (msg.sender === "user") return <div key={idx} className="message user">{msg.text}</div>;
          if (msg.sender === "bot") {
            if (msg.typing)
              return <div key={idx} className="message bot typing"><span className="dot" /><span className="dot" /><span className="dot" /></div>;
            if (msg.payload) {
              if (Array.isArray(msg.payload)) {
                return (
                  <div key={idx} className="message bot">
                    {msg.payload.map((doc, i) => (
                      <div key={i} className="bot-card">
                        <div className="bot-result">{doc.document}</div>
                        <div className="bot-reason">الحالة: {doc.status} - {doc.reason}</div>
                      </div>
                    ))}
                  </div>
                );
              }
              return <div key={idx} className="message bot"><BotCard payload={msg.payload} /></div>;
            }
            return <div key={idx} className="message bot">{msg.text}</div>;
          }
          return null;
        })}
      </div>

      <div className="chat-input-container">
        <input
          type="text"
          className="chat-input"
          placeholder="اكتب سؤالك هنا..."
          value={input}
          onChange={(e) => setInput(e.target.value)}
          onKeyDown={(e) => e.key === "Enter" && sendMessage()}
        />
        <button className="chat-send-btn" onClick={sendMessage} disabled={loading}>
          {loading ? "..." : "إرسال"}
        </button>
      </div>
    </div>
  );
}

export default App;
