import struct, sys
def rect(xmin,xmax,ymin,ymax):
    vals=[xmin,xmax,ymin,ymax]; nb=max(v.bit_length() for v in vals)+1
    bits=format(nb,'05b')+''.join(format(v & ((1<<nb)-1),'0%db'%nb) for v in vals)
    bits+= '0'*((8-len(bits)%8)%8)
    return bytes(int(bits[i:i+8],2) for i in range(0,len(bits),8))
def tag(code,data):
    if len(data)<63: return struct.pack('<H',(code<<6)|len(data))+data
    return struct.pack('<HI',(code<<6)|0x3f,len(data))+data
# simple placeholder action: push "x"; push 1; setVariable; end
act = bytes([0x96]) + struct.pack('<H',4) + b'\x00x\x00\x00'  # push string "x" -> type0 'x\0' ... 
act = bytes([0x00])
body = rect(0,1280*20,0,720*20) + struct.pack('<HH',30<<8,1)
body += tag(69, struct.pack('<I',0))          # FileAttributes
body += tag(9, b'\x00\x00\x00')               # SetBackgroundColor
body += tag(12, act)                           # DoAction
body += tag(1, b'')                            # ShowFrame
body += tag(0, b'')                            # End
swf = b'FWS' + bytes([8]) + struct.pack('<I', 8+len(body)) + body
open(sys.argv[1],'wb').write(swf)
