#!/usr/bin/env python3
"""Mock mínim de la Bot API de Telegram per provar tgb sense token ni xarxa."""
import json, sys, threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs

S = {"updates": [], "next_id": 5000, "msgs": [], "msg_id": 100}
L = threading.Lock()


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _j(self, o, c=200):
        b = json.dumps(o).encode()
        self.send_response(c)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(n)
        if self.path == "/inject":
            u = json.loads(raw or b"{}")
            with L:
                S["next_id"] += 1
                u["update_id"] = S["next_id"]
                S["updates"].append(u)
            return self._j({"ok": True})
        if self.path == "/dump":
            return self._j({"ok": True, "result": S["msgs"]})
        p = {k: v[0] for k, v in parse_qs(raw.decode()).items()}
        m = self.path.rsplit("/", 1)[-1]
        if m == "getMe":
            return self._j({"ok": True, "result": {"username": "mockbot", "first_name": "Mock"}})
        if m == "getWebhookInfo":
            return self._j({"ok": True, "result": {"url": ""}})
        if m == "deleteWebhook":
            return self._j({"ok": True, "result": True})
        if m == "sendMessage":
            with L:
                S["msgs"].append({"text": p.get("text"), "markup": p.get("reply_markup")})
                mid = S["msg_id"]
                S["msg_id"] += 1
            return self._j({"ok": True, "result": {"message_id": mid}})
        if m == "getUpdates":
            off = int(p.get("offset", 0))
            with L:
                res = [u for u in S["updates"] if u["update_id"] >= off]
            return self._j({"ok": True, "result": res})
        return self._j({"ok": False, "description": "unknown " + m})


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
