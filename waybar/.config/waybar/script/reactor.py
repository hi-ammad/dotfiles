#!/usr/bin/env python3
import json
import math
import os
import shutil
import sys
import tempfile
import time
from pathlib import Path
from sampling import cpu_ticks as ticks, cpu_usage, memory_info
import fcntl

if len(sys.argv) != 2 or sys.argv[1] not in {"cpu", "ram", "disk"}:
    raise SystemExit("Usage: reactor.py cpu|ram|disk")
mode = sys.argv[1]
colors = {'cpu':'#7aa2f7','ram':'#bb9af7','disk':'#7dcfff'}
icons = {
    'cpu':'<rect x="8" y="8" width="6" height="6" rx="1"/><path d="M9 6v2m4-2v2m-4 6v2m4-2v2M6 9h2m-2 4h2m6-4h2m-2 4h2"/>',
    'ram':'<rect x="6" y="8" width="10" height="6" rx="1"/><path d="M8 10v2m3-2v2m3-2v2M8 14v2m3-2v2m3-2v2"/>',
    'disk':'<rect x="6" y="7" width="10" height="8" rx="2"/><path d="M6 12h10m-8 1.5h2"/>'}
root = Path(os.environ.get('XDG_RUNTIME_DIR', str(Path.home()/'.cache'))) / 'spectral-waybar' / 'reactor'
root.mkdir(parents=True, mode=0o700, exist_ok=True)
def atomic(path, data):
    name = None
    try:
        with tempfile.NamedTemporaryFile(mode='w', dir=root, delete=False) as f:
            name = f.name
            f.write(data)
        os.replace(name, path)
    finally:
        if name is not None:
            Path(name).unlink(missing_ok=True)
def cpu():
    p=root/'cpu-state.json'; now=time.monotonic(); b=ticks()
    try:
        old=json.loads(p.read_text()); a=old['ticks']
        if not 0 < now-old['time'] < 20 or b[0]<=a[0]: raise ValueError()
    except (OSError,ValueError,KeyError,TypeError,IndexError):
        a=b; time.sleep(.15); b=ticks(); now=time.monotonic()
    atomic(p,json.dumps({'ticks':b,'time':now}))
    return cpu_usage(a, b)
# Serialize state and slot changes for multiple Waybar outputs.
with (root / f'{mode}.lock').open('a') as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    try:
        if mode=='cpu':
            value=cpu(); tip='CPU utilization'
        elif mode=='ram':
            d = memory_info()
            value=100*(1-d['MemAvailable']/d['MemTotal']); tip='RAM | available %.1f GiB' %(d['MemAvailable']/1048576)
        else:
            total,used,free=shutil.disk_usage('/'); value=math.ceil(100*used/(used+free)) if used+free else 0; tip='Disk / | %.1f GiB used / %.1f GiB total | %.1f GiB available' %(used/2**30,total/2**30,free/2**30)
        value=max(0,min(100,round(value))); label=f'{value}%'; tip=f'{mode.upper()} {label} | {tip}'
    except (OSError,ValueError,KeyError,ZeroDivisionError,TypeError):
        value=0; label='N/A'; tip=f'{mode.upper()} unavailable'
    c=colors[mode]; circumference=2*math.pi*10; arc=circumference*value/100
    progress='' if not value else f'<circle cx="11" cy="11" r="10" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-dasharray="{arc:.3f} {circumference:.3f}" transform="rotate(-90 11 11)"/>'
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="56" height="22" viewBox="0 0 56 22"><circle cx="11" cy="11" r="10" fill="none" stroke="#343b50" stroke-width="2"/>{progress}<g fill="none" stroke="{c}" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">{icons[mode]}</g><text x="24" y="15.5" font-family="Maple Mono NF, monospace" font-size="11.75" fill="{c}">{label}</text></svg>'
    # Bounded cache: alternate paths to force image refresh; content is atomic.
    marker=root/f'{mode}-slot'
    previous_slot = None
    try:
        previous_slot = marker.read_text().strip()
        slot = 1 - int(previous_slot) if previous_slot in {"0", "1"} else 0
    except (OSError, ValueError):
        slot = 0
    if previous_slot in {"0", "1"}:
        current = root / f'{mode}-{previous_slot}.svg'
        try:
            if current.read_text() == svg:
                print(current)
                print(tip)
                raise SystemExit(0)
        except OSError:
            pass

    p = root / f'{mode}-{slot}.svg'
    atomic(p, svg)
    atomic(marker, str(slot))
    print(p)
    print(tip)
