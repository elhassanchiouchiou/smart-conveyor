import argparse, collections, csv, io, json, struct, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from functools import reduce
from operator import xor

lock=threading.Lock()
state=dict(total=0,rejects=0,flags=0,frames=0,missing=0,invalid=0,last=0,error='Waiting for FPGA',planned=0.,running=0.,baseline=0,base_reject=0)
events=collections.deque(maxlen=100)
history=collections.deque(maxlen=36000)

def event(s): events.appendleft([time.strftime('%H:%M:%S'),s])
def parse(buf):
    while True:
        p=buf.find(b'\xaa\x55')
        if p<0:
            buf[:]=buf[-1:] if buf.endswith(b'\xaa') else b''; return
        del buf[:p]
        if len(buf)<11:return
        if reduce(xor,buf[2:10],0)!=buf[10]:
            with lock:state['invalid']+=1
            del buf[0];continue
        yield struct.unpack('<HHHH',buf[2:10]);del buf[:11]

def ingest(seq,total,rejects,flags):
    now=time.monotonic()
    with lock:
        old=state.copy(); dt=now-old['last']
        if old['last'] and dt<0.5:
            gap=(seq-old['seq']-1)%65536
            if gap<32768:state['missing']+=gap
            else:event('Sequence restarted')
            state['planned']+=dt
            if old['flags'] & 8192:state['running']+=dt
        if old['frames']==0 or total<old['total'] or rejects<old['rejects']:
            state.update(planned=0.,running=0.,baseline=total,base_reject=rejects)
            event('Session baseline / counter reset')
        for bit,label in [(13,'Production enabled'),(14,'Fault'),(6,'Jam'),(7,'Emergency stop'),(1,'Reject actuator')]:
            if (old['flags']^flags)&(1<<bit):event(label+(' ON' if flags&(1<<bit) else ' OFF'))
        state.update(seq=seq,total=total,rejects=rejects,flags=flags,last=now,error='',frames=old['frames']+1)
        history.append([time.strftime('%Y-%m-%d %H:%M:%S'),seq,total,rejects,flags])

def reader(port):
    import serial
    while True:
        try:
            with serial.Serial(port,115200,timeout=.2) as ser:
                buf=bytearray()
                while True:
                    buf.extend(ser.read(ser.in_waiting or 1))
                    for packet in parse(buf):ingest(*packet)
        except (serial.SerialException,OSError) as e:
            with lock:state['error']=str(e)
            time.sleep(2)

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path=='/api':
            with lock:d=dict(state);d['online']=not d['error'] and time.monotonic()-d['last']<1;d['events']=list(events)
            body=json.dumps(d).encode();typ='application/json'
        elif self.path=='/csv':
            f=io.StringIO();w=csv.writer(f);w.writerow(['host_time','sequence','total','rejects','flags'])
            with lock:w.writerows(history)
            body=f.getvalue().encode();typ='text/csv'
        elif self.path=='/':body=Path(__file__).with_name('index.html').read_bytes();typ='text/html; charset=utf-8'
        else:self.send_error(404);return
        self.send_response(200);self.send_header('Content-Type',typ);self.send_header('Cache-Control','no-store')
        if self.path=='/csv':self.send_header('Content-Disposition','attachment; filename=production.csv')
        self.end_headers();self.wfile.write(body)
    def log_message(self,*args):pass

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--port',default='COM8');p.add_argument('--http',type=int,default=8000);a=p.parse_args()
    threading.Thread(target=reader,args=(a.port,),daemon=True).start()
    print(f'SMART-CONVEYOR: http://127.0.0.1:{a.http} | {a.port}')
    ThreadingHTTPServer(('127.0.0.1',a.http),Handler).serve_forever()
