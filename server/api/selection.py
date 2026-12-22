"""Stable choices across previews, queue recovery and retries."""
from collections import Counter
import hashlib
import json


def track_keys(items):
    counts = Counter()
    keys = []
    for item in items:
        identity = item.get("track_id") or item.get("video_id")
        if not identity:
            identity = hashlib.sha256(json.dumps([
                item.get(k) for k in ("artist", "title", "disc", "nn")
            ]).encode()).hexdigest()
        counts[identity] += 1
        keys.append(f"{identity}:{counts[identity]}")
    return keys


def select_tracks(job, keys):
    if not isinstance(keys, list) or not keys or not all(isinstance(k, str) for k in keys):
        raise ValueError("Выбери хотя бы один трек")
    wanted = set(keys)
    items = job["items"]
    selected = [dict(it, selection_key=k) for k, it in zip(track_keys(items), items) if k in wanted]
    if len(selected) != len(keys):
        raise ValueError("Треклист изменился. Открой релиз заново.")
    job.update(items=selected, selection=keys, album_size=len(items),
               total=len(selected), total_raw=len(selected),
               track_titles=[it["title"] for it in selected])


def scope(job):
    return str(job.get("album_id")), frozenset(job.get("selection") or ())


def subset(job):
    return bool(job.get("selection")) and len(job["selection"]) < job.get("album_size", 0)


def retry_selection(job, record):
    """Keep the original scope for history, skip successful tracks on retry."""
    if record.get("selection"):
        select_tracks(job, record["selection"])
        done = set(record.get("done_keys") or []) & set(record["selection"])
        if done and len(done) < len(record["selection"]):
            job.update(done_keys=sorted(done), done=len(done))
