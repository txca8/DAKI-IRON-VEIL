import hashlib
import importlib.util
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[3] / "tools" / "mock_pack_server.py"
SPEC = importlib.util.spec_from_file_location("mock_pack_server", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class RangeServerTests(unittest.TestCase):
    def setUp(self):
        self.payload = bytes(range(256)) * 8
        self.etag = '"' + hashlib.sha256(self.payload).hexdigest() + '"'

    def test_full_response(self):
        status, headers, body = MODULE.resolve_request(self.payload, self.etag, "", None)
        self.assertEqual(status, 200)
        self.assertEqual(body, self.payload)
        self.assertEqual(int(headers["Content-Length"]), len(self.payload))

    def test_valid_range_and_etag(self):
        status, headers, body = MODULE.resolve_request(
            self.payload, self.etag, "bytes=100-", self.etag
        )
        self.assertEqual(status, 206)
        self.assertEqual(headers["Content-Range"], f"bytes 100-{len(self.payload)-1}/{len(self.payload)}")
        self.assertEqual(body, self.payload[100:])

    def test_changed_etag_restarts_with_full_body(self):
        status, _headers, body = MODULE.resolve_request(
            self.payload, self.etag, "bytes=100-", '"changed"'
        )
        self.assertEqual(status, 200)
        self.assertEqual(body, self.payload)

    def test_unsatisfiable_range(self):
        status, headers, body = MODULE.resolve_request(
            self.payload, self.etag, f"bytes={len(self.payload)}-", self.etag
        )
        self.assertEqual(status, 416)
        self.assertEqual(headers["Content-Range"], f"bytes */{len(self.payload)}")
        self.assertEqual(body, b"")


if __name__ == "__main__":
    unittest.main()
