"""JxQA offline registration installer. NEVER writes outside repo sandbox/.

stage: copy only the paired item tables from two read-only sources.
install: apply the addon to a staged fixture or an independently cloned game.
rollback: restore exactly the original bytes; refuse if files drifted.
No executable starts, no database writes, no original token changes.
"""
import argparse, hashlib, json, os, re, stat, tempfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
SANDBOX=ROOT/"sandbox"
PAYLOAD=ROOT/"addon/payload"
MANIFEST=ROOT/"addon/manifest.json"
ID=4964
ORIG=(b"6",b"1",b"4911")
NEW=(b"6",b"1",str(ID).encode())
SCRIPT=b"\\script\\addons\\jxqa\\jxqa_item.lua"
MARKER=".jxqa-sandbox.json"
JOURNAL=".jxqa-install.json"
TXN=".jxqa-transaction"

def sha(b):return hashlib.sha256(b).hexdigest().upper()
def within(path,root):
    try:path.resolve().relative_to(root.resolve());return True
    except ValueError:return False
def target_path(arg):
    requested=Path(os.path.abspath(arg))
    p=requested.resolve()
    if requested!=p or SANDBOX.absolute()!=SANDBOX.resolve() or not within(SANDBOX,ROOT) or not within(p,SANDBOX) or p==SANDBOX.resolve():
        raise ValueError("Target must be a dedicated directory under repository sandbox/")
    return p
def safe(path,root):
    if not within(path,root) or path.absolute()!=path.resolve():raise ValueError("Unsafe target path "+str(path))
    # A clone with junctions or hard-linked data is not an independent target.
    for part in (path,*path.parents):
        try:info=part.lstat()
        except FileNotFoundError:info=None
        if info and (stat.S_ISLNK(info.st_mode) or
                     getattr(info,"st_file_attributes",0)&getattr(stat,"FILE_ATTRIBUTE_REPARSE_POINT",0) or
                     (stat.S_ISREG(info.st_mode) and info.st_nlink!=1)):
            raise ValueError("Unsafe linked/reparse path "+str(part))
        if part==root:break
    return path
def item_tables(base):
    return sorted((base/"settings/item").rglob("magicscript*.txt"))
def tuple_rows(raw,key):
    return [l.rstrip(b"\r\n").split(b"\t") for l in raw.splitlines() if tuple(l.split(b"\t")[1:4])==key]
def patched_table(raw,rel,manifest):
    if tuple_rows(raw,NEW):raise ValueError("Item ID collision: "+rel)
    original=tuple_rows(raw,ORIG)
    if len(original)!=1 or len(original[0])!=30:raise ValueError("Original tuple missing/ambiguous/schema mismatch: "+rel)
    if original[0][13].lower()!=b"\\script\\global\\mel\\item\\lenhbainhiemvu.lua":
        raise ValueError("Original item has unexpected script: "+rel)
    for id,expected in manifest["letter_registration"].items():
        rows=tuple_rows(raw,(b"6",b"1",id.encode("ascii")))
        if len(rows)!=1 or len(rows[0])!=30 or rows[0][13].lower()!=expected["script"].lower().encode("ascii"):
            raise ValueError("Letter registration mismatch: "+rel+" item "+id)
    fields=original[0].copy()
    fields[0]=b"JxQA - "+fields[0]
    fields[3]=NEW[2];fields[8]=b"<enter>JxQA - Quest Assistant<enter>Thon Tran / Mon Phai / Long Ngu / Hoang Kim"
    fields[13]=SCRIPT
    ending=b"\r\n" if b"\r\n" in raw else b"\n"
    patched=raw+(b"" if raw.endswith(b"\n") else ending)+b"\t".join(fields)+ending
    assert len(tuple_rows(patched,NEW))==1 and tuple_rows(patched,ORIG)==original
    return patched

def manifest_contract():
    raw=MANIFEST.read_bytes()
    manifest=json.loads(raw.decode("utf8"))
    files={}
    for f in manifest["files"]:
        rel=f["path"]
        if not re.fullmatch(r"server1/script/addons/jxqa/(?:[a-zA-Z0-9_-]+/)*[a-zA-Z0-9_-]+\.lua",rel) or rel.lower() in (k.lower() for k in files):
            raise ValueError("Unexpected or duplicate payload path: "+rel)
        content=safe(PAYLOAD/rel,PAYLOAD).read_bytes()
        if len(content)!=f["bytes"] or sha(content)!=f["sha256"]:raise ValueError("Payload manifest mismatch: "+rel)
        files[rel]=content
    if set(files)!={p.relative_to(PAYLOAD).as_posix() for p in PAYLOAD.rglob("*") if p.is_file()}:
        raise ValueError("Payload inventory differs from manifest")
    evidence=set()
    for row in manifest["evidence"]:
        rel=row["path"]
        if not re.fullmatch(r"data/verified/[a-zA-Z0-9_-]+\.json",rel) or rel.lower() in evidence:
            raise ValueError("Unexpected evidence path: "+rel)
        evidence.add(rel.lower())
        if sha(safe(ROOT/rel,ROOT).read_bytes())!=row["sha256"]:raise ValueError("Evidence manifest mismatch: "+rel)
    return manifest,sha(raw),files
def replace_bytes(dest,raw):
    # Replacing instead of truncating also protects hard-linked source files.
    fd,name=tempfile.mkstemp(prefix=".jxqa-",suffix=".tmp",dir=dest.parent)
    tmp=Path(name)
    try:
        with os.fdopen(fd,"wb") as f:
            f.write(raw)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp,dest)
    finally:
        if tmp.exists():tmp.unlink()
def write_json(dest,value):
    replace_bytes(dest,(json.dumps(value,indent=2)+"\n").encode("utf-8"))
def json_bytes(value):return (json.dumps(value,indent=2)+"\n").encode("utf-8")
def pending_name(rel):return sha(rel.encode("utf8"))+".tmp"
def txn_write(target,dest,raw):
    # A single exclusively-owned, path-derived scratch file. Interrupted
    # writes can be checked against expected pre/post bytes before cleanup.
    scratch=safe(target/TXN/pending_name(dest.relative_to(target).as_posix()),target)
    if not scratch.parent.is_dir():raise ValueError("Missing transaction directory")
    owned=False
    try:
        with scratch.open("xb") as f:
            owned=True
            f.write(raw);f.flush();os.fsync(f.fileno())
        os.replace(scratch,dest)
    finally:
        if owned and scratch.exists():scratch.unlink()
def make_journal(changes,manifest,digest):
    return {"schema":"jxqa.transaction.v3","version":manifest["version"],"manifest_sha256":digest,
            "item_tuple":[6,1,ID],"phase":"preparing","files":[
                {"path":rel,"before":sha(before) if before is not None else None,"after":sha(after)}
                for rel,(before,after) in changes.items()]}
def journal_write(target,j):
    txn_write(target,safe(target/JOURNAL,target),json_bytes(j))
def recover_pending(target,expected,allow_missing=False):
    folder=safe(target/TXN,target)
    if not folder.exists():
        if allow_missing:return
        raise ValueError("Missing transaction directory")
    if not folder.is_dir():raise ValueError("Invalid transaction directory")
    entries=list(folder.iterdir())
    if not entries:return
    if len(entries)!=1:raise ValueError("Unexpected transaction contents; preserve for review")
    p=safe(entries[0],target)
    if not p.is_file() or p.name not in expected:raise ValueError("Unexpected transaction contents; preserve for review")
    raw=p.read_bytes()
    if not any(want.startswith(raw) for want in expected[p.name]):
        raise ValueError("Unexpected transaction bytes; preserve for review")
    p.unlink()
def table_inventory(target):
    return {p.relative_to(target).as_posix():sha(safe(p,target).read_bytes())
            for kind in ("server1","Client") for p in item_tables(target/kind)}
def verify_target_sources(target,manifest):
    # This is compatibility validation, not proof that the native clone has
    # independent database/save/processes. Do not read or write those.
    mismatches=[]
    for row in manifest["target_files"]:
        rel=Path(row["path"])
        if rel.is_absolute() or ".." in rel.parts or not rel.parts or rel.parts[0] not in ("script","settings","pak","lang","package.ini"):
            raise ValueError("Unsafe compatibility path")
        p=safe(target/"server1"/rel,target)
        if not p.is_file() or sha(p.read_bytes())!=row["sha256"]:mismatches.append(row["path"])
    for name in manifest.get("target_absent",[]):
        rel=Path(name)
        if rel.is_absolute() or ".." in rel.parts or not rel.parts or rel.parts[0]!="maps" or not rel.name.endswith("_region_s.dat"):
            raise ValueError("Unsafe packed-region absence path")
        if safe(target/"server1"/rel,target).exists():
            mismatches.append(name+" (loose map override)")
    if mismatches:raise ValueError("Target quest source differs from audited profile: "+ascii(mismatches))
def stage(target,server,client):
    target=target_path(target)
    if target.exists():raise ValueError("Stage requires a new sandbox folder")
    sources={"server1":Path(server).resolve(),"Client":Path(client).resolve()}
    files=[]
    for kind,src in sources.items():
        tables=item_tables(src)
        if not tables or not (src/"settings/item/magicscript.txt").is_file():raise ValueError("Missing root magicscript: "+kind)
        for p in tables:
            rel=p.relative_to(src); files.append((kind,rel,p.read_bytes()))
    target.mkdir(parents=True)
    for kind,rel,raw in files:
        dest=safe(target/kind/rel,target);dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(raw)
    # This is a config fixture, NOT a bootable game clone.
    write_json(target/MARKER,{"kind":"registration-fixture","source":{k:str(v) for k,v in sources.items()},"tables":table_inventory(target)})
    print("staged",len(files),"tables",target)

def preflight(target,bootstrap_recovery=False):
    target=target_path(target)
    # Never auto-mark a preexisting folder or arbitrary game path.
    if not safe(target/MARKER,target).is_file():raise ValueError("Missing sandbox marker; use stage or mark-clone")
    if safe(target/JOURNAL,target).exists() or (target/JOURNAL).is_symlink():raise ValueError("Already installed or unsafe journal; rollback before reinstall")
    if safe(target/".jxqa-backup",target).exists():raise ValueError("Backup directory already exists")
    if not bootstrap_recovery and safe(target/TXN,target).exists():raise ValueError("Pending transaction; rollback before reinstall")
    marker=json.loads(safe(target/MARKER,target).read_text(encoding="utf-8"))
    if marker.get("kind") not in ("registration-fixture","user-confirmed-isolated-clone"):raise ValueError("Unknown sandbox kind")
    if marker.get("tables")!=table_inventory(target):raise ValueError("Item table inventory drift; re-stage or inspect")
    manifest,_,files=manifest_contract()
    if marker["kind"]=="user-confirmed-isolated-clone":
        for rel in ("script/dailogsys/dailogsay.lua","script/task/system/task_string.lua","script/lib/string.lua"):
            if not safe(target/"server1"/rel,target).is_file():raise ValueError("Missing engine dependency: "+rel)
        token=safe(target/"server1/script/global/mel/item/lenhbainhiemvu.lua",target)
        if not token.is_file() or sha(token.read_bytes())!=manifest["source_reference"]["sha256"]:
            raise ValueError("Original token differs from pinned JxV5.2 baseline; use a compatible adapter")
        verify_target_sources(target,manifest)
    tables={}
    for kind in ("server1","Client"):
        base=target/kind
        candidates=item_tables(base)
        if not (base/"settings/item/magicscript.txt").is_file():raise ValueError("Missing "+kind+" table")
        for p in candidates:
            raw=safe(p,target).read_bytes()
            if tuple_rows(raw,NEW):raise ValueError("Item ID collision: "+str(p))
            if p.name!="magicscript.txt":continue
            rel=p.relative_to(target).as_posix()
            tables[rel]=(raw,patched_table(raw,rel,manifest))
    # Both sides must have matching variant paths and matching original ID/schema.
    server_variants={x.split("/",1)[1] for x in tables if x.startswith("server1/")}
    client_variants={x.split("/",1)[1] for x in tables if x.startswith("Client/")}
    if server_variants!=client_variants:raise ValueError("Server/client variant mismatch")
    for rel,raw in files.items():
        dest=safe(target/rel,target)
        if dest.exists():raise ValueError("Addon path collision: "+rel)
        tables[rel]=(None,raw)
    # Scan explicit numeric references in the cloned scripts when a clone exists.
    pattern=re.compile(rb"(?<!\d)4964(?!\d)")
    for p in (target/"server1/script").rglob("*.lua"):
        if pattern.search(safe(p,target).read_bytes()):raise ValueError("Existing numeric reference to candidate ID: "+str(p))
    return tables

def install(target):
    target=target_path(target)
    changes=preflight(target)
    backups=target/".jxqa-backup"
    if backups.exists() or backups.is_symlink():raise ValueError("Backup directory already exists")
    manifest,digest,_=manifest_contract()
    # Journal before backup writes, with explicit phases. No target file changes
    # are allowed until every backup is durable and applying phase is recorded.
    journal=make_journal(changes,manifest,digest)
    safe(target/TXN,target).mkdir()
    try:
        journal_write(target,journal)
        for rel,(original,patched) in changes.items():
            if original is not None:
                back=safe(backups/rel,target);back.parent.mkdir(parents=True,exist_ok=True)
                txn_write(target,back,original)
                if sha(back.read_bytes())!=sha(original):raise IOError("Backup verification failed")
        journal["phase"]="applying"
        journal_write(target,journal)
        for rel,(original,patched) in changes.items():
            dest=safe(target/rel,target)
            if (sha(dest.read_bytes()) if dest.is_file() else None)!=(sha(original) if original is not None else None):raise ValueError("Pre-write drift: "+rel)
            dest.parent.mkdir(parents=True,exist_ok=True)
            txn_write(target,dest,patched)
            if sha(dest.read_bytes())!=sha(patched):raise IOError("Write verification failed")
    except BaseException:
        # The journal is durable. Recovery accepts a mixture of before/after
        # states, including a crash during rollback; refuse any external drift.
        rollback(target)
        raise
    print("installed",len(changes),"files; tuple",tuple(NEW),"; verified")

def rollback(target):
    target=target_path(target)
    manifest,digest,payload=manifest_contract()
    journal_path=safe(target/JOURNAL,target)
    if not journal_path.exists():
        # Crash before the first journal rename: prove every preimage and
        # absence of backup/payload, then remove only the reserved scratch.
        if not safe(target/TXN,target).is_dir():raise ValueError("No installed or pending transaction")
        changes=preflight(target,bootstrap_recovery=True)
        j=make_journal(changes,manifest,digest)
        recover_pending(target,{pending_name(JOURNAL):[json_bytes(j)]})
        safe(target/TXN,target).rmdir()
        print("rollback verified initial intent; no target writes")
        return
    j=json.loads(journal_path.read_text(encoding="utf-8"))
    if j.get("schema")!="jxqa.transaction.v3" or j.get("version")!=manifest["version"] or j.get("manifest_sha256")!=digest:
        raise ValueError("Journal requires the exact installer and manifest of its release")
    phase=j.get("phase")
    if j.get("item_tuple")!=[6,1,ID] or not j.get("files") or phase not in ("preparing","applying","restored"):raise ValueError("Invalid journal")
    marker=json.loads(safe(target/MARKER,target).read_text(encoding="utf-8"))
    if marker.get("kind") not in ("registration-fixture","user-confirmed-isolated-clone"):raise ValueError("Unknown sandbox kind")
    original_tables={k:v for k,v in marker["tables"].items() if k.endswith("/magicscript.txt")}
    journal_tables={}
    journal_payload={}
    seen=set()
    backup_files=set()
    owned_dirs=set()
    expected_pending={pending_name(JOURNAL):[json_bytes(dict(j,phase=p)) for p in ("preparing","applying","restored")]}
    backup_root=safe(target/".jxqa-backup",target)
    for entry in j["files"]:
        rel=entry["path"]
        table=bool(re.fullmatch(r"(server1|Client)/settings/item/(?:[a-zA-Z0-9_-]+/)*magicscript\.txt",rel))
        lua=bool(re.fullmatch(r"server1/script/addons/jxqa/(?:[a-zA-Z0-9_-]+/)*[a-zA-Z0-9_-]+\.lua",rel))
        if rel.lower() in seen or not (table or lua) or (entry["before"] is None)!=lua:raise ValueError("Unsafe or duplicate journal path: "+rel)
        if not re.fullmatch(r"[0-9A-F]{64}",entry["after"]):raise ValueError("Invalid journal digest")
        seen.add(rel.lower())
        dest=safe(target/rel,target)
        if dest.exists() and not dest.is_file():raise ValueError("Drift: "+rel)
        actual=sha(dest.read_bytes()) if dest.is_file() else None
        allowed=(entry["before"],entry["after"]) if phase=="applying" else (entry["before"],)
        if actual not in allowed:raise ValueError("Drift: "+rel)
        if entry["before"] is not None:
            journal_tables[rel]=entry["before"]
            back=safe(target/".jxqa-backup"/entry["path"],target)
            for parent in back.parents:
                if parent==backup_root:break
                owned_dirs.add(parent)
            if back.is_file():
                raw=back.read_bytes()
                if sha(raw)!=entry["before"]:raise ValueError("Backup drift: "+entry["path"])
                backup_files.add(back)
            elif phase=="applying" or back.exists():raise ValueError("Backup drift: "+entry["path"])
            else:raw=dest.read_bytes()
            patched=patched_table(raw,rel,manifest)
            if sha(raw)!=entry["before"] or sha(patched)!=entry["after"]:
                raise ValueError("Table journal differs from preimage/registration contract: "+rel)
            expected_pending[pending_name(rel)]=[raw,patched]
            expected_pending[pending_name(".jxqa-backup/"+rel)]=[raw]
        else:
            journal_payload[rel]=entry["after"]
            if rel in payload:expected_pending[pending_name(rel)]=[payload[rel]]
    if journal_tables!=original_tables:raise ValueError("Journal tables differ from marked preimage")
    if journal_payload!={rel:sha(raw) for rel,raw in payload.items()}:
        raise ValueError("Journal payload differs from manifest")
    if set(p for p in backup_root.rglob("*") if not p.is_dir())!=backup_files:
        raise ValueError("Unexpected backup contents; preserve for review")
    if any(p.is_symlink() or p not in owned_dirs for p in backup_root.rglob("*") if p.is_dir()):
        raise ValueError("Unexpected backup directories; preserve for review")
    recover_pending(target,expected_pending,allow_missing=phase=="restored")
    for entry in reversed(j["files"]):
        dest=safe(target/entry["path"],target)
        actual=sha(dest.read_bytes()) if dest.is_file() else None
        if (dest.exists() and not dest.is_file()) or actual not in (entry["before"],entry["after"]):
            raise ValueError("Drift during rollback: "+entry["path"])
        if entry["before"] is None:
            if dest.exists():dest.unlink()
        else:
            if sha(dest.read_bytes())!=entry["before"]:
                raw=safe(target/".jxqa-backup"/entry["path"],target).read_bytes()
                if sha(raw)!=entry["before"]:raise ValueError("Backup drift during rollback: "+entry["path"])
                txn_write(target,dest,raw)
            assert sha(dest.read_bytes())==entry["before"]
    # Verify every registered path before discarding the journal. Clean only
    # owned backup files; never recursively delete user-added content.
    for entry in j["files"]:
        dest=safe(target/entry["path"],target)
        if (sha(dest.read_bytes()) if dest.is_file() else None)!=entry["before"] or (dest.exists() and not dest.is_file()):
            raise ValueError("Rollback final verification failed: "+entry["path"])
    if phase!="restored":
        j["phase"]="restored"
        journal_write(target,j)
    for back in backup_files:
        safe(back,target)
        if sha(back.read_bytes())==original_tables[back.relative_to(backup_root).as_posix()]:
            back.unlink()
    for d in sorted(owned_dirs,key=lambda p:len(p.parts),reverse=True):
        safe(d,target)
        if d.is_dir() and not d.is_symlink() and not any(d.iterdir()):d.rmdir()
    if backup_root.exists() and not any(backup_root.iterdir()):backup_root.rmdir()
    if safe(target/TXN,target).exists():safe(target/TXN,target).rmdir()
    (target/JOURNAL).unlink()
    print("rollback verified",len(j["files"]),"files; originals restored")

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("action",choices=["stage","mark-clone","check","install","rollback","uninstall"])
    ap.add_argument("target")
    ap.add_argument("--server");ap.add_argument("--client")
    ap.add_argument("--isolated-clone",action="store_true",help="Confirm separate client, server and database; do not point at PLAY")
    args=ap.parse_args();target=target_path(args.target)
    if args.action=="stage":
        if not args.server or not args.client:ap.error("stage requires --server and --client")
        stage(target,args.server,args.client)
    elif args.action=="mark-clone":
        if not args.isolated_clone:ap.error("Requires explicit --isolated-clone")
        if not target.is_dir() or (target/MARKER).exists() or not (target/"server1/settings/item/magicscript.txt").is_file() or not (target/"Client/settings/item/magicscript.txt").is_file():raise ValueError("Not a new paired clone")
        write_json(safe(target/MARKER,target),{"kind":"user-confirmed-isolated-clone","tables":table_inventory(target)})
    elif args.action=="check":print("preflight OK",len(preflight(target)),"changes")
    elif args.action=="install":install(target)
    else:rollback(target)

if __name__=="__main__":main()
