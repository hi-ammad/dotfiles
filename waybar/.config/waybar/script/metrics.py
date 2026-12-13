#!/usr/bin/env python3
import html
import json
from pathlib import Path
import shutil
import subprocess
import sys
import threading
import time

from sampling import cpu_ticks, cpu_usage, ram_usage

BLUE, PURPLE, FG, MUTED = '#7aa2f7', '#bb9af7', '#c0caf5', '#565f89'
GREEN, ORANGE, RED, YELLOW = '#9ece6a', '#ff9e64', '#f7768e', '#e0af68'

def span(text, color):
    return f'<span foreground="{color}">{html.escape(str(text))}</span>'

def emit(text, tooltip, cls='normal'):
    print(json.dumps({'text': text, 'tooltip': tooltip, 'class': cls}, ensure_ascii=False), flush=True)


def temp():
    # Prefer named CPU sensors; never substitute an unrelated GPU/disk sensor.
    values=[]
    for h in Path('/sys/class/hwmon').glob('hwmon*'):
        try:
            if (h/'name').read_text().strip() not in {'k10temp','coretemp','zenpower','cpu_thermal'}: continue
            for p in h.glob('temp*_input'):
                try: values.append(int(p.read_text())/1000)
                except (OSError, ValueError): pass
        except OSError: pass
    return round(max(values)) if values else None

UPDATE_INTERVAL = 900

updates = None
update_checked = False

def check_updates():
    global updates, update_checked
    while True:
        if shutil.which('checkupdates'):
            try:
                p=subprocess.run(['checkupdates'],capture_output=True,text=True,timeout=90)
                updates=len(p.stdout.splitlines()) if p.returncode==0 else 0 if p.returncode==2 else None
            except (OSError,subprocess.TimeoutExpired): updates=None
        update_checked = True
        time.sleep(UPDATE_INTERVAL)

def network_up():
    try:
        # Check for an IPv4 or IPv6 default route, not internet reachability.
        v4=Path('/proc/net/route').read_text().splitlines()[1:]
        if any(len(x.split())>3 and x.split()[1]=='00000000' and int(x.split()[3],16)&1 for x in v4): return True
        v6=Path('/proc/net/ipv6_route').read_text().splitlines()
        return any(len(x.split())>=10 and x.split()[0]=='0'*32 and x.split()[1]=='00' and x.split()[-1]!='lo' and int(x.split()[-2],16)&1 for x in v6)
    except (OSError,ValueError): return None

def identity_loop():
    threading.Thread(target=check_updates,daemon=True).start()
    previous=cpu_ticks(); high_cpu=high_ram=0
    cache = {}

    def cached(key, interval, reader):
        now = time.monotonic()
        if key not in cache or now - cache[key][0] >= interval:
            cache[key] = (now, reader())
        return cache[key][1]

    while True:
        time.sleep(2)
        current=cpu_ticks(); cpu=cpu_usage(previous,current); previous=current
        ram = ram_usage()
        temperature = cached('temp', 5, temp)
        disk = cached('disk', 30, lambda: shutil.disk_usage('/'))
        free = 100 * disk.free / disk.total
        online = cached('network', 5, network_up)
        high_cpu=high_cpu+1 if cpu>=85 else 0; high_ram=high_ram+1 if ram>=85 else 0
        issues=[]
        if temperature is not None and temperature>=85: issues.append(('Hot',RED))
        if free<10: issues.append(('Disk Low',RED))
        if high_ram>=3: issues.append(('RAM High',ORANGE))
        if high_cpu>=3: issues.append(('CPU High',ORANGE))
        if online is False: issues.append(('Offline',MUTED))
        if updates: issues.append((f'{updates} Updates',YELLOW))
        label,color=issues[0] if issues else ((('Updates N/A' if update_checked else 'Checking'),MUTED) if updates is None else ('Healthy',GREEN))
        mins=int(float(Path('/proc/uptime').read_text().split()[0]))//60
        days,rem=divmod(mins,1440); hours,minutes=divmod(rem,60)
        uptime=(f'{days}d ' if days else '')+f'{hours}h {minutes:02d}m'
        sep=span(' / ',MUTED)
        text=span('󰆍 Arche BTW',BLUE)+sep+span('Linux',FG)+sep+span(uptime,PURPLE)+sep+span('● '+label,color)
        tip=f'CPU: {cpu}%\nRAM: {ram}%\nCPU temperature: {temperature if temperature is not None else "Unavailable"}\nRoot disk free: {free:.1f}%\nDefault network route: {online}\nRepository updates: {updates if updates is not None else "Unknown / checking"}\nUptime: {uptime}\nStatus only covers monitored metrics.'
        if issues: tip+='\nAlerts: '+', '.join(x[0] for x in issues)
        emit(text,tip)

if __name__=='__main__':
    if len(sys.argv) != 2 or sys.argv[1] not in {"identity", "temp"}:
        raise SystemExit("Usage: metrics.py identity|temp")

    mode = sys.argv[1]
    if mode=='identity': identity_loop()
    elif mode=='temp':
        v=temp(); emit('󰔏 '+(f'{v}°C' if v is not None else '—'), 'CPU temperature' if v is not None else 'CPU sensor unavailable')
