import random
random.seed(7);P=[];exp=[];mem={}
def lui(rd,v):P.append((v&0xfffff)<<12|rd<<7|0x37)
def addi(rd,rs,i):P.append((i&0xfff)<<20|rs<<15|rd<<7|0x13)
def li(rd,v):
    hi=(v+0x800)>>12;lui(rd,hi);addi(rd,rd,(v&0xfff))
def st(f,rs2,rs1,i):P.append((i>>5&0x7f)<<25|rs2<<20|rs1<<15|f<<12|(i&31)<<7|0x23)
def lw(rd,rs1,i):P.append((i&0xfff)<<20|rs1<<15|2<<12|rd<<7|3)
ad=[0,4,0x3fc,0x400,0x404,0x7fc,0x7f8,0x200]
for a in ad:
    v=random.getrandbits(32);li(1,v);st(2,1,0,a);[mem.__setitem__(a+k,v>>8*k&255) for k in range(4)]
li(5,0x200000)
for _ in range(400):
    a=random.choice(ad);f=random.choice([0,1,2,3,3])
    if f==3: lw(2,0,a);st(2,2,5,0);exp.append(sum(mem[a+k]<<8*k for k in range(4)))
    else:
        n=1<<f;a+=random.randrange(0,4,n);v=random.getrandbits(32);li(1,v);st(f,1,0,a)
        for k in range(n):mem[a+k]=v>>8*k&255
for a in ad: lw(2,0,a);st(2,2,5,0);exp.append(sum(mem[a+k]<<8*k for k in range(4)))
P.append(0x00100073)
open('p.hex','w').write('\n'.join('%08x'%x for x in P));open('e.hex','w').write('\n'.join('%08x'%x for x in exp));print(len(P),len(exp))
