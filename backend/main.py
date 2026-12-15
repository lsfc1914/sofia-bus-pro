import os
import time
import urllib.error
import urllib.request
from fastapi import FastAPI, HTTPException, Response

app = FastAPI(title="Sofia Bus Pro API", version="0.1.0")

UPSTREAM = "https://gtfs.sofiatraffic.bg/api/v1"
CACHE_TTL = int(os.getenv("CACHE_TTL_SECONDS", "10"))
cache = {}

FEEDS = {
    "vehicle-positions": "vehicle-positions",
    "trip-updates": "trip-updates",
    "alerts": "alerts",
}

@app.get("/health")
def health():
    return {"status": "ok", "service": "sofia-bus-pro-api"}

@app.get("/api/v1/{feed_name}")
def realtime_feed(feed_name: str):
    if feed_name not in FEEDS:
        raise HTTPException(status_code=404, detail="Unknown GTFS realtime feed")

    now = time.time()
    cached = cache.get(feed_name)
    if cached and now - cached["timestamp"] < CACHE_TTL:
        return Response(
            content=cached["body"],
            media_type="application/x-protobuf",
            headers={"Cache-Control": f"public, max-age={CACHE_TTL}"},
        )

    url = f"{UPSTREAM}/{FEEDS[feed_name]}"
    request = urllib.request.Request(
        url,
        headers={"Accept": "application/x-protobuf", "User-Agent": "SofiaBusPro/1.0"},
    )
    try:
        with urllib.request.urlopen(request, timeout=15) as upstream:
            body = upstream.read()
            if upstream.status != 200:
                raise HTTPException(status_code=502, detail="Upstream GTFS feed unavailable")
    except urllib.error.URLError as exc:
        if cached:
            return Response(content=cached["body"], media_type="application/x-protobuf")
        raise HTTPException(status_code=502, detail="Sofia Traffic feed request failed") from exc

    cache[feed_name] = {"body": body, "timestamp": now}
    return Response(
        content=body,
        media_type="application/x-protobuf",
        headers={"Cache-Control": f"public, max-age={CACHE_TTL}"},
    )
