#!/usr/bin/env python3
"""Add the public landing page to the shared Caddy process without replacing it."""

import json
from urllib.request import Request, urlopen


ADMIN = "http://127.0.0.1:2019"
HOSTS = ["byreynolds.uk", "www.byreynolds.uk"]
ROOT = "/opt/Byreynolds"
CERT_TAG = "byreynolds-cert"
CERTIFICATE_FILE = "/home/deploy/.config/byreynolds/origin.pem"
KEY_FILE = "/home/deploy/.config/byreynolds/origin.key"


def request(path, method="GET", payload=None):
    body = None if payload is None else json.dumps(payload).encode()
    req = Request(
        f"{ADMIN}{path}",
        data=body,
        method=method,
        headers={"Content-Type": "application/json"} if body else {},
    )
    with urlopen(req, timeout=10) as response:
        return response.read()


security_headers = {
    "handler": "headers",
    "response": {
        "set": {
            "Cache-Control": ["public, max-age=300"],
            "X-Content-Type-Options": ["nosniff"],
            "Referrer-Policy": ["strict-origin-when-cross-origin"],
            "Permissions-Policy": ["camera=(), microphone=(), geolocation=()"],
        }
    },
}

handlers = [
    security_headers,
    {
        "encodings": {"gzip": {}, "zstd": {}},
        "handler": "encode",
        "prefer": ["zstd", "gzip"],
    },
    {"handler": "file_server", "root": ROOT},
]

routes_path = "/config/apps/http/servers/srv0/routes"
routes = json.loads(request(routes_path) or b"[]")
landing_index = next(
    (
        index
        for index, route in enumerate(routes)
        if any(set(HOSTS) & set(match.get("host", [])) for match in route.get("match", []))
    ),
    None,
)

if landing_index is None:
    request(
        routes_path,
        "POST",
        {
            "match": [{"host": HOSTS}],
            "handle": [
                {
                    "handler": "subroute",
                    "routes": [{"handle": handlers}],
                }
            ],
            "terminal": True,
        },
    )
else:
    nested_route_path = (
        f"{routes_path}/{landing_index}/handle/0/routes/0/handle"
    )
    request(nested_route_path, "PATCH", handlers)
    request(f"{routes_path}/{landing_index}/match/0/host", "PATCH", HOSTS)

# Load a certificate dedicated to the apex names. The existing shared certificate
# does not include the zone apex, so using it here would produce a Cloudflare 526.
certificate_files_path = "/config/apps/tls/certificates/load_files"
certificate_files = json.loads(request(certificate_files_path) or b"[]")
if not any(item.get("certificate") == CERTIFICATE_FILE for item in certificate_files):
    request(
        certificate_files_path,
        "POST",
        {"certificate": CERTIFICATE_FILE, "key": KEY_FILE, "tags": [CERT_TAG]},
    )

# Keep the apex names out of any other certificate policy.
tls_policies_path = "/config/apps/http/servers/srv0/tls_connection_policies"
tls_policies = json.loads(request(tls_policies_path) or b"[]")
for index, policy in enumerate(tls_policies):
    policy_sni = policy.get("match", {}).get("sni", [])
    if any(host in policy_sni for host in HOSTS) and policy.get("certificate_selection", {}).get("any_tag") != [CERT_TAG]:
        request(
            f"{tls_policies_path}/{index}/match/sni",
            "PATCH",
            [name for name in policy_sni if name not in HOSTS],
        )

tls_policies = json.loads(request(tls_policies_path) or b"[]")
has_landing_policy = any(
    policy.get("match", {}).get("sni") == HOSTS
    and policy.get("certificate_selection", {}).get("any_tag") == [CERT_TAG]
    for policy in tls_policies
)
if not has_landing_policy:
    default_policy_index = next(
        (index for index, policy in enumerate(tls_policies) if "match" not in policy),
        len(tls_policies),
    )
    request(
        f"{tls_policies_path}/{default_policy_index}",
        "PUT",
        {
            "certificate_selection": {"any_tag": [CERT_TAG]},
            "match": {"sni": HOSTS},
        },
    )

print("Caddy now serves byreynolds.uk and www.byreynolds.uk from /opt/Byreynolds")
