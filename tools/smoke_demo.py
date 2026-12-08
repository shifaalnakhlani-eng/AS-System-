"""Exercise the fictional patient, doctor, staff and admin routes against the local app."""
import argparse
from datetime import datetime, timedelta, timezone
from getpass import getpass
from http.cookiejar import CookieJar
from urllib.parse import urlencode
from urllib.request import build_opener, HTTPCookieProcessor

def session():
    return build_opener(HTTPCookieProcessor(CookieJar()))

def load(client, base, path, payload=None):
    with client.open(base+path, data=urlencode(payload).encode() if payload is not None else None, timeout=12) as r:
        html=r.read().decode(errors="replace")
        assert "Fatal error" not in html and r.status==200, (path, html[:700])
        return r.url,html

def log_in(base, name, password, expected):
    client=session()
    path, _=load(client,base,"/auth/login.php",{"email":name+"@example.invalid","password":password})
    assert expected in path, (name,path)
    return client

def run(base,password):
    path,_=load(session(),base,"/admin/admin_dashboard.php")
    assert "/auth/login.php" in path
    patient=log_in(base,"student",password,"/patient/dashboard.php")
    provider=log_in(base,"doctor",password,"/provider/dashboard.php")
    admin=log_in(base,"admin",password,"/admin/admin_dashboard.php")
    reception=log_in(base,"reception",password,"/admin/staff_dashboard.php")
    day=(datetime.now(timezone(timedelta(hours=8)))+timedelta(days=1)).date().isoformat()
    _,html=load(patient,base,"/patient/browse_slots.php?type=MEDICAL&date="+day)
    assert "Demo Doctor" in html
    options=urlencode({"provider_id":1,"date":day,"time":"09:00:00","type":"MEDICAL"})
    path,html=load(patient,base,"/patient/book_appointment.php?"+options,
                   {"notes":"Fictional appointment workflow test."})
    assert "/patient/appointments.php" in path and "Demo Doctor" in html
    for client, endpoint, expected in (
        (provider,"/provider/appointments.php","Demo Student"),
        (admin,"/admin/appointment_management.php","Demo Student"),
        (reception,"/admin/staff_dashboard.php","CHECK"),
        (admin,"/admin/audit_logs.php","APPOINTMENT_CREATED"),
    ):
        _,html=load(client,base,endpoint)
        assert expected.lower() in html.lower(), endpoint
    path,_=load(patient,base,"/admin/admin_dashboard.php")
    assert "/admin/admin_dashboard.php" not in path
    print("Fictional accounts, booking, provider and admin visibility, audit log, and role redirects verified.")

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url",default="http://127.0.0.1:8095")
    args=parser.parse_args()
    run(args.url.rstrip("/"),getpass("Demo password: "))
