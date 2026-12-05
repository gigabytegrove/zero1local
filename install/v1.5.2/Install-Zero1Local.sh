#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
command -v python3 >/dev/null || { echo 'Python 3 is required.' >&2; exit 1; }
exec python3 - "$@" <<'PY'
import argparse, base64, datetime, fcntl, hashlib, ipaddress, json, os
import pathlib, re, shutil, subprocess, sys, tempfile, time, urllib.error, urllib.request, uuid, zipfile

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        raise RuntimeError("Unexpected redirect from factory API")

VERSION = '1.5.2'
SHA = '29c8e54e98bdf072cbba9dedbaa5c2a5f44accc4eaf0066830de753067ddab5f'
PAYLOAD_SHA = '7484bbb396c0cf29cabae62894409915ada646af2db51837b6eb0e4058ca9ebc'
PAYLOAD = 'Zero1Local-v' + VERSION + '.tar.gz'
ZIP = 'Zero1Local-v' + VERSION + '-production.zip'
URL = 'https://github.com/gigabytegrove/zero1local/releases/download/v' + VERSION + '/' + ZIP
API = '/docker/api/v1'
KEY_COMMAND = '''set -eu
mkdir -p /host/root/.ssh
chmod 700 /host/root/.ssh
PUBKEY="$(printf '%s' "$PUBKEY_B64" | base64 -d)"
touch /host/root/.ssh/authorized_keys
if ! grep -qxF "$PUBKEY" /host/root/.ssh/authorized_keys; then
    printf '%s\\n' "$PUBKEY" >> /host/root/.ssh/authorized_keys
fi
chmod 600 /host/root/.ssh/authorized_keys
chown 0:0 /host/root/.ssh
chown 0:0 /host/root/.ssh/authorized_keys'''
HOST_COMMAND = '''set -eu
cfg=/etc/ssh/sshd_config
stamp="$(date +%Y%m%d-%H%M%S)"
backup="${cfg}.pre-zero1-${stamp}"
marker="__MARKER__"
cp -a "$cfg" "$backup"
if grep -Eq '^[[:space:]]*ListenAddress[[:space:]]+127\\.0\\.0\\.1([[:space:]]*(#.*)?)?$' "$cfg"; then
  sed -i -E 's|^[[:space:]]*ListenAddress[[:space:]]+127\\.0\\.0\\.1([[:space:]]*(#.*)?)?$|ListenAddress 0.0.0.0|' "$cfg"
elif ! grep -Eq '^[[:space:]]*ListenAddress[[:space:]]+0\\.0\\.0\\.0([[:space:]]*(#.*)?)?$' "$cfg"; then
  printf '\\nListenAddress 0.0.0.0\\n' >> "$cfg"
fi
/usr/sbin/sshd -t
printf '%s\\n' 'zero1local-factory-root-ready' > "$marker"
chmod 0600 "$marker"
if systemctl reload ssh 2>/dev/null; then :; else systemctl reload sshd; fi'''

def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1024*1024), b''):
            h.update(chunk)
    return h.hexdigest()

def records(obj):
    if isinstance(obj, dict):
        yield obj
        for value in obj.values():
            yield from records(value)
    elif isinstance(obj, list):
        for value in obj:
            yield from records(value)

def container_id(obj):
    if isinstance(obj, str) and obj.strip():
        return obj.strip()
    if isinstance(obj, dict):
        for key in ('id','ID','containerId','containerID','container_id'):
            if isinstance(obj.get(key), str) and obj[key].strip():
                return obj[key].strip()
        for key in ('data','result','container'):
            value = container_id(obj.get(key))
            if value:
                return value
    return None

def alpine_ready(obj):
    # The captured factory inventory distinguishes downloaded from downloading.
    if not isinstance(obj, dict) or not isinstance(obj.get('data'), dict):
        return False
    rows = obj['data'].get('downloaded', [])
    return isinstance(rows, list) and any(
        isinstance(row, dict) and row.get('imageName') == 'alpine:latest'
        and row.get('arch') in ('arm64', 'aarch64')
        and row.get('status') == 'success' for row in rows
    )

def alpine_pull_record(obj):
    data = obj.get('data') if isinstance(obj, dict) else None
    rows = data.get('downloading', []) if isinstance(data, dict) else []
    if not isinstance(rows, list):
        return None
    matches = [r for r in rows if isinstance(r, dict) and r.get('imageName') == 'alpine:latest']
    return max(matches, key=lambda r: str(r.get('created', '')), default=None)

class Installer:
    def __init__(self, args):
        self.args = args
        self.ip = str(ipaddress.IPv4Address(args.nas))
        if not any(ipaddress.IPv4Address(self.ip) in ipaddress.IPv4Network(n)
                   for n in ('10.0.0.0/8','172.16.0.0/12','192.168.0.0/16','169.254.0.0/16')):
            raise ValueError('Use the private IPv4 address of the NAS.')
        self.serial = pathlib.Path(args.serial_file).read_text().strip() if args.serial_file else (args.serial or '')
        if (args.serial_file is not None or args.serial is not None) and not self.serial:
            raise ValueError('Explicitly supplied factory serial is empty.')
        if self.serial and not re.fullmatch(r'[A-Za-z0-9_-]{1,128}', self.serial):
            raise ValueError('Invalid serial format.')
        self.state = pathlib.Path.home()/'.local/state/zero1local'
        self.state.mkdir(mode=0o700, parents=True, exist_ok=True)
        self.lock = (self.state/(self.ip+'.lock')).open('a')
        fcntl.flock(self.lock, fcntl.LOCK_EX|fcntl.LOCK_NB)
        self.work = pathlib.Path(tempfile.mkdtemp(prefix='install-'+VERSION+'-', dir=self.state))
        self.logfile = (self.work/'install.log').open('a', buffering=1)
        self.key = pathlib.Path.home()/'.ssh/yxk_zero1_ed25519'
        self.auth = []
        self.remote = '/root/zero1local-deploy-'+uuid.uuid4().hex
        self.created = []
        self.opener = urllib.request.build_opener(urllib.request.ProxyHandler({}), NoRedirect())

    def log(self, msg, console=True):
        msg = str(msg)
        if self.serial:
            msg = msg.replace(self.serial, '[serial redacted]')
        stamp = datetime.datetime.now(datetime.timezone.utc).isoformat()
        if console:
            print(msg, flush=True)
        print(stamp+' '+msg, file=self.logfile, flush=True)

    def run(self, argv, timeout=30, interactive=False, stream=False):
        stdin = open('/dev/tty', 'rb') if interactive else subprocess.DEVNULL
        try:
            if stream:
                # Remote output is recorded without replacing its real exit status.
                with subprocess.Popen(argv, stdin=stdin, stdout=subprocess.PIPE,
                                      stderr=subprocess.STDOUT, text=True,
                                      errors='replace', bufsize=1) as p:
                    try:
                        for line in p.stdout:
                            self.log(line.rstrip('\r\n'))
                        return p.wait(), ''
                    except BaseException:
                        p.terminate()
                        raise
            r = subprocess.run(argv, stdin=stdin, stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT, text=True, errors='replace', timeout=timeout)
            return r.returncode, r.stdout
        finally:
            if interactive:
                stdin.close()

    def ssh(self, port, command, auth=None, interactive=False, stream=False, tty=False, quiet=False):
        opts = self.auth if auth is None else auth
        argv = ['ssh','-o','StrictHostKeyChecking=accept-new','-o','ConnectTimeout=8',
                '-o','ServerAliveInterval=15','-o','ServerAliveCountMax=3',
                '-o','BatchMode='+('no' if interactive else 'yes'),
                '-tt' if tty else '-T','-p',str(port),*opts,'root@'+self.ip,command]
        rc, out = self.run(argv, timeout=30, interactive=interactive, stream=stream)
        self.log(f"SSH port={port} exit={rc}", console=False)
        if out.strip(): self.log(out.strip(), console=not quiet)
        if 'REMOTE HOST IDENTIFICATION HAS CHANGED' in out or 'Host key verification failed' in out:
            raise RuntimeError('SSH host key verification failed; verify the target identity before retrying.')
        return rc == 0

    def api(self, method, path, body=None, timeout=30):
        self.log('Factory API: '+method+' '+path, console=not (method == 'GET' and path == '/images'))
        if body is not None:
            logged_body = dict(body)
            if 'env' in logged_body:
                logged_body['env'] = ['[redacted]' for _ in logged_body['env']]
            self.log('Factory API request body: '+json.dumps(logged_body, ensure_ascii=True), console=False)
        headers = {'Cookie':'serial='+self.serial,'Accept':'application/json'}
        data = None
        if body is not None:
            headers['Content-Type'] = 'application/json'
            data = json.dumps(body).encode()
        req = urllib.request.Request('http://'+self.ip+API+path, data=data, headers=headers, method=method)
        try:
            with self.opener.open(req, timeout=timeout) as r:
                raw = r.read(4*1024*1024+1)
                self.log(f'Factory API HTTP {r.status}: {method} {path}', console=False)
        except urllib.error.HTTPError as exc:
            detail = exc.read(8192).decode('utf-8', errors='replace')
            self.log(f'Factory API HTTP {exc.code}: {method} {path}: {detail}', console=False)
            raise
        except (urllib.error.URLError, TimeoutError) as exc:
            self.log(f'Factory API transport error: {method} {path}: {exc}', console=False)
            raise
        if len(raw)>4*1024*1024: raise RuntimeError('Factory API response too large')
        obj = json.loads(raw) if raw.strip() else None
        self.log('Factory API response: '+method+' '+path+' :: '+json.dumps(obj, ensure_ascii=True), console=False)
        if isinstance(obj,dict) and 'code' in obj and str(obj['code'])!='200':
            raise RuntimeError('Factory API rejected '+method+' '+path+' (code '+str(obj['code'])+')')
        return obj

    def prepare(self):
        for cmd in ('ssh','scp','ssh-keygen'):
            if not shutil.which(cmd): raise RuntimeError('Required command missing: '+cmd)
        archive = self.work/ZIP
        if self.args.package:
            shutil.copyfile(self.args.package, archive)
        else:
            self.log('Downloading published release '+VERSION)
            with urllib.request.urlopen(URL, timeout=60) as r, archive.open('xb') as f:
                remaining = 128*1024*1024
                while True:
                    chunk = r.read(1024*1024)
                    if not chunk: break
                    remaining -= len(chunk)
                    if remaining < 0: raise RuntimeError('Release exceeds size limit')
                    f.write(chunk)
        if digest(archive)!=SHA: raise RuntimeError('Published ZIP SHA-256 mismatch')
        with zipfile.ZipFile(archive) as z:
            for name in (PAYLOAD,'deploy-on-nas.sh','SHA256SUMS.txt'):
                if z.namelist().count(name)!=1: raise RuntimeError('Missing or duplicate member: '+name)
                with z.open(name) as src, (self.work/name).open('xb') as dst:
                    shutil.copyfileobj(src,dst)
        sums = {}
        for line in (self.work/'SHA256SUMS.txt').read_text().splitlines():
            h, name = line.split(None,1)
            sums[name.strip()] = h.lower()
        for name in (PAYLOAD,'deploy-on-nas.sh'):
            if digest(self.work/name)!=sums.get(name): raise RuntimeError('Member checksum mismatch: '+name)
        if digest(self.work/PAYLOAD)!=PAYLOAD_SHA:
            raise RuntimeError('Windows release payload SHA-256 mismatch')
        self.log('PASS: Published ZIP and both deployment members verified.')

    def ensure_key(self):
        self.key.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
        if not self.key.exists():
            rc,_ = self.run(['ssh-keygen','-q','-t','ed25519','-N','','-C','yxk-zero1-admin','-f',str(self.key)])
            if rc: raise RuntimeError('SSH key generation failed')
        self.key.chmod(0o600)
        rc,pub = self.run(['ssh-keygen','-y','-f',str(self.key)])
        pub = pub.strip()
        if rc or not re.fullmatch(r'ssh-ed25519 [A-Za-z0-9+/=]+(?: [^\r\n]*)?',pub):
            raise RuntimeError('Dedicated key must be a usable ED25519 key')
        self.auth = ['-o','IdentitiesOnly=yes','-i',str(self.key)]
        return pub

    def wait(self, seconds, predicate, label, interval=2):
        deadline = time.monotonic()+seconds
        while True:
            if predicate(): return
            if time.monotonic()>=deadline: raise RuntimeError(label)
            time.sleep(interval)

    def create(self,name,command,env,network,volumes):
        body = dict(image='alpine:latest',name=name,cmd=['/bin/sh','-c',command],
                    env=env,networks=[network],volumes=volumes,restartPolicy='no',
                    cpuShares=0,memory=0,exposedPorts={},portBindings={},capAdd=[],capDrop=[],privileged=False)
        self.log('Creating factory container '+name)
        try:
            obj = self.api('POST','/containers',body)
        except Exception:
            self.log('Create failed or response was lost; inspect exact name '+name+' before retrying.')
            raise
        cid = container_id(obj) or name
        if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]{0,127}',cid):
            self.created.append(name)
            raise RuntimeError('Unexpected factory container identifier')
        self.created.append(cid)
        self.api('POST','/containers/'+cid+'/start')

    def cleanup(self):
        failed=[]
        for cid in reversed(self.created):
            try: self.api('POST','/containers/'+cid+'/stop?timeout=5')
            except Exception as e: self.log('Stop warning: '+str(e))
            for attempt in range(3):
                try:
                    self.api('DELETE','/containers/'+cid)
                    break
                except Exception as e:
                    self.log('Delete warning: '+str(e))
                    if attempt==2: failed.append(cid)
                    else: time.sleep(1)
        self.created=failed
        if failed: raise RuntimeError('Temporary container cleanup failed: '+', '.join(failed))

    def acquire_alpine(self):
        inventory = self.api('GET','/images')
        if alpine_ready(inventory):
            self.log('PASS: Alpine ARM64 already downloaded.')
            return
        prior = alpine_pull_record(inventory)
        retry = bool(prior and prior.get('status') == 'failed')
        if prior is None or retry:
            self.log('Retrying failed Alpine pull.' if retry else 'Requesting Alpine ARM64 pull.')
            self.api('POST','/images/pull',{'imageName':'alpine:latest','retry':retry},90)
        else:
            self.log('Existing Alpine acquisition found; monitoring it.')
        started = time.monotonic()
        deadline = started + 600
        previous = None
        while time.monotonic() < deadline:
            try:
                inventory = self.api('GET','/images',timeout=15)
            except (urllib.error.URLError, TimeoutError) as exc:
                if isinstance(exc, urllib.error.HTTPError) and exc.code not in (429, 502, 503, 504):
                    raise
                self.log('Transient image inventory error: '+str(exc))
                time.sleep(3)
                continue
            if alpine_ready(inventory):
                self.log('PASS: Alpine ARM64 downloaded.')
                return
            row = alpine_pull_record(inventory)
            status = str(row.get('status', 'unknown')) if row else 'not listed'
            error = str(row.get('error') or '') if row else ''
            state = (status, error, str(row.get('created', '')) if row else '')
            if state != previous:
                self.log('Factory Alpine status: '+status+(' - '+error if error else ''))
                previous = state
            if status == 'failed':
                # Allow the old failed record a brief grace period after retry.
                if not (retry and row == prior and time.monotonic()-started < 15):
                    raise RuntimeError('Factory Alpine pull failed: '+(error or 'no detail')+'. Check NAS Docker daemon logs.')
            time.sleep(3)
        raise RuntimeError('Alpine ARM64 pull did not complete within 600 seconds; last state: '+str(previous))

    def inventory_snapshot(self, reason):
        # Windows records best-effort inventory evidence; it is not proof of
        # container creation, start or cleanup on this factory wrapper.
        try:
            self.log('Factory inventory snapshot: '+reason, console=False)
            return self.api('GET','/containers')
        except Exception as exc:
            self.log('Factory inventory snapshot unavailable: '+reason+' :: '+str(exc), console=False)
            return None

    def bootstrap(self):
        pub = self.ensure_key()
        self.acquire_alpine()
        names = ('yxk-root-key-'+datetime.datetime.now().strftime('%H%M%S'),'yxk-ssh-forward')
        inventory = self.inventory_snapshot('before bootstrap')
        if inventory is not None and any(n in json.dumps(inventory) for n in names):
            raise RuntimeError('Factory bootstrap container name already exists; refusing to replace it')
        marker = '/root/.zero1local-factory-root-'+uuid.uuid4().hex[:12]+'.ready'
        try:
            self.create(names[0],KEY_COMMAND,['PUBKEY_B64='+base64.b64encode(pub.encode()).decode()],'bridge',['/:/host:rw'])
            time.sleep(2)
            self.inventory_snapshot('after key-container start')
            self.create(names[1], 'apk add --no-cache socat >/dev/null 2>&1 || exit 20\nexec socat TCP4-LISTEN:2222,bind='+self.ip+',reuseaddr,fork TCP4:127.0.0.1:22', [],'host',[])
            time.sleep(4)
            self.inventory_snapshot('after forward-container start')
            self.wait(180,lambda:self.ssh(2222,'test "$(id -u)" = 0',quiet=True), 'Factory TCP/2222 SSH failed; check socat and appliance egress.')
            self.ssh(2222,HOST_COMMAND.replace('__MARKER__',marker))
            prove = 'test "$(id -u)" = 0 && grep -qxF zero1local-factory-root-ready '+marker+' && /usr/sbin/sshd -t'
            self.wait(30,lambda:self.ssh(22,prove,quiet=True),'Direct root SSH transition failed')
            if not self.ssh(22,'rm -f '+marker+' && test "$(id -u)" = 0'):
                raise RuntimeError('Could not clear bootstrap completion marker')
        except BaseException:
            try: self.cleanup()
            except Exception as e: self.log('Additional cleanup error: '+str(e))
            raise
        else:
            self.cleanup()
            self.inventory_snapshot('after exact-ID cleanup')
        if not self.ssh(22,'test "$(id -u)" = 0 && /usr/sbin/sshd -t'):
            raise RuntimeError('Direct root SSH failed after cleanup')

    def install(self):
        self.log('Zero1Local '+VERSION+' Alpha | target '+self.ip)
        self.log('Verbose log: '+str(self.work/'install.log'))
        self.log('Back up important NAS data before installing. Storage initialization is destructive.')
        self.log('[1/6] Verifying release')
        self.prepare()
        self.log('[2/6] Establishing root access')
        root = 'test "$(id -u)" = 0'
        if self.key.is_file():
            self.auth=['-o','IdentitiesOnly=yes','-i',str(self.key)]
        if self.auth and self.ssh(22,root,quiet=True): pass
        elif self.ssh(22,root,auth=[],quiet=True): self.auth=[]
        elif self.serial: self.bootstrap()
        elif self.args.interactive_ssh and self.ssh(22,root,auth=[],interactive=True): self.auth=[]
        else: raise RuntimeError('Root unavailable; supply factory --serial-file or --serial, or --interactive-ssh for an existing root password.')
        interactive = self.args.interactive_ssh and not self.auth
        self.log('PASS: Root SSH established.')
        self.log('[3/6] Creating deployment staging: '+self.remote)
        if not self.ssh(22,'install -d -m 0700 '+self.remote,interactive=interactive): raise RuntimeError('Remote staging failed')
        self.log('[4/6] Uploading release')
        for name in (PAYLOAD,'deploy-on-nas.sh'):
            rc,_=self.run(['scp','-O','-o','StrictHostKeyChecking=accept-new','-o','ConnectTimeout=8',
                           '-o','BatchMode='+('no' if interactive else 'yes'),*self.auth,'--',str(self.work/name),'root@'+self.ip+':'+self.remote+'/'+name],interactive=interactive,stream=True)
            if rc: raise RuntimeError('Upload failed: '+name)
        script=self.remote+'/deploy-on-nas.sh'
        initialize=self.args.initialize_storage
        if not self.ssh(22,'chmod 0700 '+script+' && bash '+script+(' --initialize-storage' if initialize else ''),
                        interactive=interactive or initialize,stream=True,tty=initialize):
            raise RuntimeError('Official deployment rejected or failed; remote staging retained: '+self.remote)
        if not self.ssh(22,'rm -rf -- '+self.remote,interactive=interactive): self.log('WARNING: remote staging cleanup failed')
        self.log('Installation successful: http://'+self.ip+'/')
        self.log('Compatibility: http://'+self.ip+':8088/')
        self.log('Recovery: http://'+self.ip+':8089/')


def main():
    parser=argparse.ArgumentParser(description='Zero1Local 1.5.2 Linux installer (Bash launcher; Python 3 standard library)')
    parser.add_argument('nas',help='Private IPv4 address of the NAS')
    group=parser.add_mutually_exclusive_group()
    group.add_argument('--serial-file',help='File containing factory serial (recommended)')
    group.add_argument('--serial',help='Factory serial (visible in shell history/process arguments)')
    parser.add_argument('--package',help='Local official production ZIP; otherwise download')
    parser.add_argument('--initialize-storage',action='store_true',help='Invoke official interactive initializer')
    parser.add_argument('--interactive-ssh',action='store_true',help='Allow password prompts for an already accessible root SSH service')
    args=parser.parse_args()
    if (args.initialize_storage or args.interactive_ssh):
        try:
            with open('/dev/tty','rb'): pass
        except OSError: parser.error('Interactive operation requires a terminal')
    inst=None
    try:
        inst=Installer(args)
        inst.install()
    except (Exception,KeyboardInterrupt) as e:
        if inst: inst.log('FAILED: '+str(e)+'\nLog: '+str(inst.work/'install.log'))
        else: print('FAILED: '+str(e),file=sys.stderr)
        return 1
    finally:
        if inst:
            inst.logfile.close()
            inst.lock.close()
    return 0

if __name__=='__main__': sys.exit(main())
PY
