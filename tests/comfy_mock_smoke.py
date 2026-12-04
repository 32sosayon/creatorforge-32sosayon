"""Run from project root. Godot's GUI action uses a loopback fixture, not model inference."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json, os, pathlib, struct, subprocess, tempfile, threading, zlib

IDENT = "12345678-aaaa-bbbb-cccc-123456789012"
def chunk(kind, data):
    raw = kind + data
    return struct.pack(">I", len(data)) + raw + struct.pack(">I", zlib.crc32(raw))
PNG = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(b"\0\x11\x22\x33")) + chunk(b"IEND", b"")
calls = []
class Handler(BaseHTTPRequestHandler):
    def log_message(self, *_args):
        pass
    def respond(self, data, code=200, mime="application/json"):
        self.send_response(code)
        self.send_header("Content-Type", mime)
        data = data if isinstance(data, bytes) else json.dumps(data).encode()
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)
    def do_POST(self):
        calls.append(self.path)
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        if self.path != "/prompt" or body["prompt"]["6"]["inputs"]["text"] != "Prueba sintética: neón azul" or body["prompt"]["9"]["inputs"]["filename_prefix"] != "creatorforge":
            return self.respond({"error": "bad request"}, 400)
        self.respond({"prompt_id": IDENT})
    def do_GET(self):
        calls.append(self.path)
        if self.path == "/history/" + IDENT:
            return self.respond({IDENT: {"outputs": {"9": {"images": [{"filename": "creatorforge_01.png", "type": "output", "subfolder": ""}]}}, "status": {"completed": True}}})
        if self.path == "/view?type=output&filename=creatorforge_01.png":
            return self.respond(PNG, mime="image/png")
        self.respond({}, 404)

with tempfile.TemporaryDirectory(prefix="creatorforge-comfy-test-") as temp, ThreadingHTTPServer(("127.0.0.1", 0), Handler) as server:
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    flow = pathlib.Path(temp) / "api.json"
    flow.write_text(json.dumps({"6": {"class_type": "CLIPTextEncode", "inputs": {"text": ""}}, "9": {"class_type": "SaveImage", "inputs": {"filename_prefix": "ignored"}}}))
    env = dict(os.environ, COMFY_MOCK_PORT=str(server.server_port), COMFY_MOCK_FLOW=str(flow), XDG_DATA_HOME=temp, XDG_CONFIG_HOME=temp)
    subprocess.run(["godot", "--headless", "--path", ".", "--script", "res://tests/comfy_mock_smoke.gd"], env=env, timeout=18, check=True)
    assert calls == ["/prompt", "/history/" + IDENT, "/view?type=output&filename=creatorforge_01.png"], calls
    server.shutdown()
